import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../core/models/models.dart';

/// Confidence at or above which an identification counts as a match. Below
/// it the sheet asks "Is this...?". Code decides, never the model.
const double snapMatchThreshold = 0.6;

/// How an identify call ended.
enum IdentifyOutcome {
  /// A candidate with confidence >= [snapMatchThreshold].
  match,

  /// A candidate, but below the threshold.
  unsure,

  /// The model said 'none', or answered with an id outside the list.
  none,

  /// The call failed or timed out.
  failed,

  /// The daily AI limit is reached: no call was made.
  limit,
}

/// Why nothing matched, picked by the model from this fixed list (it never
/// writes free text); the app shows its own message for each.
enum NoMatchReason {
  /// Not a monument at all (a cat, a person, a plate of food).
  notMonument,

  /// Too dark, blurry or close to tell.
  unclearPhoto,

  /// A monument, but none of the candidates.
  otherMonument,
}

/// Result of identifying what the visitor photographed.
class IdentifyResult {
  const IdentifyResult(this.outcome, {this.subElement, this.confidence = 0, this.reason});

  final IdentifyOutcome outcome;

  /// Set when the outcome is [IdentifyOutcome.none] and the model said why.
  final NoMatchReason? reason;

  /// The candidate the model picked (match or unsure), else null.
  final SubElement? subElement;

  /// 0..1.
  final double confidence;

  bool get isMatch => outcome == IdentifyOutcome.match && subElement != null;
}

/// Where a narration came from.
enum NarrationSource { localCache, firestore, generated, factCard }

/// Why a narration is the plain fact card instead of an AI narration.
enum NarrationFallback { limit, aiFailed, noFacts }

class NarrationResult {
  const NarrationResult({
    required this.id,
    required this.text,
    required this.lang,
    required this.depth,
    required this.source,
    this.fallback,
  });

  /// `DocIds.narration(sub, lang, depth)`.
  final String id;
  final String text;
  final String lang;
  final NarrationDepth depth;
  final NarrationSource source;
  final NarrationFallback? fallback;

  bool get isFallback => fallback != null;
}

/// OWNER: Rana Ali. Snap and Listen (proposal 4B, Implementation Guide 14):
///  * identify: photo + the candidate sub-elements -> Gemini structured
///    output whose id can ONLY be one of our ids or "none", plus confidence;
///    code applies the threshold and validates the answer
///  * narrate: the sub-element's fact card only -> Gemini at low temperature,
///    cached locally and in `narrations/`, regenerated when the facts change
///  * every Gemini call counts against the daily limit (aiUsage); at the
///    limit or on failure nothing blocks: chips still work and narration
///    falls back to the fact card read as plain text.
abstract class SnapService {
  Future<IdentifyResult> identify({required Uint8List image, required List<SubElement> candidates, String? hint});

  Future<NarrationResult> narrate({required SubElement subElement, required String lang, required NarrationDepth depth});

  /// "Wrong match? Tell us what it is": writes `corrections/`.
  Future<void> reportWrongMatch({
    required String placeId,
    String? matchedSubElementId,
    required String userNote,
    String? narrationId,
  });
}

/// The fact card read as plain text: the bullets in [lang], one after the
/// other. Used when there is no AI narration.
String factCardText(SubElement s, String lang) => factBullets(s, lang).join(' ');

/// The bullets of [s]'s fact card in [lang] ('ar' or 'en').
List<String> factBullets(SubElement s, String lang) => lang == 'ar' ? s.factCard.bulletsAr : s.factCard.bulletsEn;

/// Thin flutter_tts wrapper for Arabic / English narration. The language is
/// 'en' / 'ar' (or a full 'en-US' / 'ar-EG').
class NarrationPlayer {
  NarrationPlayer([FlutterTts? tts]) : _injected = tts;

  final FlutterTts? _injected;

  // Created on first use, so constructing the player costs nothing.
  late final FlutterTts _tts = _injected ?? FlutterTts();

  static bool _isArabic(String lang) => lang.toLowerCase().startsWith('ar');

  /// The TTS locales tried for a language, best first.
  static List<String> _locales(String lang) => _isArabic(lang) ? const ['ar-EG', 'ar-SA', 'ar'] : const ['en-US', 'en-GB', 'en'];

  final Map<String, String?> _voiceFor = {};

  Future<String?> _resolve(String lang) async {
    final key = _isArabic(lang) ? 'ar' : 'en';
    if (_voiceFor.containsKey(key)) return _voiceFor[key];
    String? found;
    for (final l in _locales(lang)) {
      try {
        final ok = await _tts.isLanguageAvailable(l);
        if (ok == true || ok == 1) {
          found = l;
          break;
        }
      } catch (e) {
        debugPrint('NarrationPlayer: $e');
        break;
      }
    }
    return _voiceFor[key] = found;
  }

  /// Whether the device has a voice for [lang] (emulators often lack Arabic).
  Future<bool> hasVoice(String lang) async => await _resolve(lang) != null;

  /// Speaks [text]; [onDone] runs when it finishes, is stopped or fails.
  Future<void> speak(String text, {required String lang, VoidCallback? onDone}) async {
    try {
      _tts.setCompletionHandler(() => onDone?.call());
      _tts.setCancelHandler(() => onDone?.call());
      _tts.setErrorHandler((_) => onDone?.call());
      await _tts.setLanguage(await _resolve(lang) ?? _locales(lang).first);
      await _tts.setSpeechRate(0.5);
      await _tts.speak(text);
    } catch (e) {
      debugPrint('NarrationPlayer: $e');
      onDone?.call();
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('NarrationPlayer: $e');
    }
  }
}
