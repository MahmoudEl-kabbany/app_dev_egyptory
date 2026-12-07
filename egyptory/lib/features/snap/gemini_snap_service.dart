import 'dart:async';
import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

import '../../core/config/app_config.dart';
import '../../core/firestore/db.dart';
import '../../core/firestore/firestore_paths.dart';
import '../../core/models/models.dart';
import '../../core/services/gemini_client.dart';
import '../../core/services/local_cache.dart';
import 'snap_service.dart';

/// Switch Snap and Listen back to the offline stub (no AI): identify always
/// asks "Is this...?" and narration reads the fact card.
/// `flutter run --dart-define=STUB_SNAP=true`.
const bool useStubSnap = bool.fromEnvironment('STUB_SNAP');

/// Stable hash of the fact card bullets a narration was generated from
/// (FNV-1a, 32 bit, over the UTF-8 bytes). When the seed changes the bullets,
/// the hash changes and the cached narration is regenerated.
String factsHash(List<String> bullets) {
  var h = 0x811c9dc5;
  for (final b in utf8.encode(bullets.join('\n'))) {
    h ^= b;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h.toRadixString(16).padLeft(8, '0');
}

/// Counts AI calls in `aiUsage/{uid_yyyymmdd}`: created with count 1, then
/// +1 per call. The rules reject the 21st, and so does [tryTake] first.
class AiUsageCounter {
  AiUsageCounter({required this._db, required this._uid, DateTime Function()? now}) : _now = now ?? DateTime.now;

  final Db _db;
  final String? Function() _uid;
  final DateTime Function() _now;

  /// Takes one AI call from today's allowance. False at the limit, when
  /// signed out, or when the counter can't be written: no Gemini call then.
  Future<bool> tryTake() async {
    final uid = _uid();
    if (uid == null) return false;
    final ref = _db.aiUsage.doc(DocIds.aiUsage(uid, _now()));
    try {
      return await _db.raw.runTransaction((tx) async {
        final snap = await tx.get(ref);
        final count = (snap.data()?['count'] as num?)?.toInt() ?? 0;
        if (count >= AppConfig.dailySnapLimit) return false;
        if (snap.exists) {
          tx.update(ref, {'count': count + 1});
        } else {
          tx.set(ref, {'count': 1});
        }
        return true;
      });
    } catch (e) {
      debugPrint('AiUsageCounter: $e');
      return false;
    }
  }
}

/// The real [SnapService]: Gemini through [GeminiClient], narrations cached
/// in [LocalCache] and `narrations/`.
class GeminiSnapService implements SnapService {
  GeminiSnapService({
    required this._gemini,
    required this._db,
    required this._cache,
    required this._uid,
    DateTime Function()? now,
    this.identifyTimeout = const Duration(seconds: 12),
    this.narrationTimeout = const Duration(seconds: 30),
  }) : usage = AiUsageCounter(db: _db, uid: _uid, now: now);

  final GeminiClient _gemini;
  final Db _db;
  final LocalCache _cache;
  final String? Function() _uid;
  final AiUsageCounter usage;
  final Duration identifyTimeout;
  final Duration narrationTimeout;

  // ---- identify -------------------------------------------------------------

  static String identifyPrompt(List<SubElement> candidates, String? hint) {
    final b = StringBuffer()
      ..writeln('A visitor photographed something at an Egyptian site. Decide which ONE of these candidates the photo shows.')
      ..writeln('Answer "none" if it shows none of them. Give your confidence from 0 to 1.')
      ..writeln('Also say what the photo is: "candidate" if it shows one of the candidates; "not_a_monument" if it is not '
          'a monument or ancient site at all (an animal, a person, food, a modern street); "unclear_photo" if it is too dark, '
          'blurry or close to tell; "other_monument" if it is a monument but none of the candidates.')
      ..writeln('Candidates:');
    for (final c in candidates) {
      b.writeln('- id: ${c.id}; name: ${c.nameEn}; look for: ${c.hintKeywords.join(', ')}');
    }
    if (hint != null && hint.trim().isNotEmpty) b.writeln("The visitor's hint: ${hint.trim()}");
    return b.toString();
  }

  static Schema identifySchema(List<SubElement> candidates) => Schema.object(properties: {
        'subElementId': Schema.enumString(enumValues: [for (final c in candidates) c.id, 'none']),
        'confidence': Schema.number(),
        'photo': Schema.enumString(enumValues: photoKinds.keys.toList()),
      });

  /// The model's 'photo' answer -> why nothing matched (null for 'candidate').
  static const Map<String, NoMatchReason?> photoKinds = {
    'candidate': null,
    'not_a_monument': NoMatchReason.notMonument,
    'unclear_photo': NoMatchReason.unclearPhoto,
    'other_monument': NoMatchReason.otherMonument,
  };

  static String _mimeOf(Uint8List bytes) =>
      bytes.length > 3 && bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47 ? 'image/png' : 'image/jpeg';

  @override
  Future<IdentifyResult> identify({required Uint8List image, required List<SubElement> candidates, String? hint}) async {
    if (candidates.isEmpty) return const IdentifyResult(IdentifyOutcome.none);
    if (!await usage.tryTake()) return const IdentifyResult(IdentifyOutcome.limit);
    try {
      final res = await _gemini.json(
        identifyPrompt(candidates, hint),
        schema: identifySchema(candidates),
        temperature: 0.2,
        images: [(bytes: image, mimeType: _mimeOf(image))],
      ).timeout(identifyTimeout);
      final id = res['subElementId'];
      final raw = res['confidence'];
      final confidence = raw is num ? raw.toDouble().clamp(0.0, 1.0) : 0.0;
      final picked = candidates.where((c) => c.id == id).firstOrNull;
      if (picked == null) {
        // 'none' or an id outside the list. An id outside the list is a bad
        // answer, so its reason isn't trusted either.
        final reason = id == 'none' ? photoKinds[res['photo']] : null;
        return IdentifyResult(IdentifyOutcome.none, reason: reason);
      }
      return IdentifyResult(
        confidence >= snapMatchThreshold ? IdentifyOutcome.match : IdentifyOutcome.unsure,
        subElement: picked,
        confidence: confidence,
      );
    } catch (e) {
      debugPrint('Snap identify: $e');
      return const IdentifyResult(IdentifyOutcome.failed);
    }
  }

  // ---- narrate --------------------------------------------------------------

  /// The rules of every narration (Implementation Guide 14: grounded in the
  /// fact card only).
  static const narrationRules =
      'Use only these facts. No outside facts, and no numbers or dates that are not in the facts. '
      'Speak to a visitor standing in front of it. Plain text, no markdown. '
      'About 70 words for the 30-second version, about 160 words for Go deeper. '
      'Write in Arabic when the language is Arabic.';

  static String narrationPrompt(SubElement s, String lang, NarrationDepth depth) {
    final arabic = lang == 'ar';
    final b = StringBuffer()
      ..writeln(narrationRules)
      ..writeln('Version: ${depth == NarrationDepth.deep ? 'Go deeper (about 160 words)' : '30-second (about 70 words)'}')
      ..writeln('Language: ${arabic ? 'Arabic' : 'English'}')
      ..writeln('Subject: ${arabic ? s.nameAr : s.nameEn}')
      ..writeln('Facts:');
    for (final f in factBullets(s, lang)) {
      b.writeln('- $f');
    }
    return b.toString();
  }

  @override
  Future<NarrationResult> narrate({required SubElement subElement, required String lang, required NarrationDepth depth}) async {
    final id = DocIds.narration(subElement.id, lang, depth.name);
    NarrationResult result(String text, NarrationSource source, [NarrationFallback? fallback]) =>
        NarrationResult(id: id, text: text, lang: lang, depth: depth, source: source, fallback: fallback);

    final bullets = factBullets(subElement, lang);
    if (bullets.isEmpty) return result('', NarrationSource.factCard, NarrationFallback.noFacts);
    final hash = factsHash(bullets);

    // 1. This device.
    final local = _cache.getMap(LocalCache.narrationsBox, id);
    if (local != null && local['factsHash'] == hash && (local['text'] as String? ?? '').isNotEmpty) {
      return result(local['text'] as String, NarrationSource.localCache);
    }

    // 2. Shared cache.
    final ref = _db.raw.collection(Col.narrations).doc(id);
    try {
      final data = (await ref.get()).data();
      final text = data?['text'] as String? ?? '';
      if (data != null && data['factsHash'] == hash && text.isNotEmpty) {
        await _cache.put(LocalCache.narrationsBox, id, {'text': text, 'factsHash': hash});
        return result(text, NarrationSource.firestore);
      }
    } catch (e) {
      debugPrint('Snap narration read: $e');
    }

    // 3. Generate (counts against the daily limit).
    final fallbackText = bullets.join(' ');
    if (!await usage.tryTake()) return result(fallbackText, NarrationSource.factCard, NarrationFallback.limit);
    final String text;
    try {
      text = (await _gemini
              .text(narrationPrompt(subElement, lang, depth), temperature: AppConfig.narrationTemperature)
              .timeout(narrationTimeout))
          .trim();
      if (text.isEmpty) throw StateError('empty narration');
    } catch (e) {
      debugPrint('Snap narration: $e');
      return result(fallbackText, NarrationSource.factCard, NarrationFallback.aiFailed);
    }
    await _cache.put(LocalCache.narrationsBox, id, {'text': text, 'factsHash': hash});
    try {
      final n = Narration(
        id: id,
        subElementId: subElement.id,
        placeId: subElement.placeId,
        lang: lang,
        depth: depth,
        text: text,
      );
      // The rules allow create only: a stale doc can't be replaced, so this
      // write fails then and the fresh text stays in the local cache.
      await ref.set({...n.toMap(), 'factsHash': hash});
    } catch (e) {
      debugPrint('Snap narration write: $e');
    }
    return result(text, NarrationSource.generated);
  }

  // ---- corrections ----------------------------------------------------------

  @override
  Future<void> reportWrongMatch({
    required String placeId,
    String? matchedSubElementId,
    required String userNote,
    String? narrationId,
  }) async {
    final uid = _uid();
    if (uid == null) throw StateError('signed out');
    await _db.corrections.add(Correction(
      uid: uid,
      placeId: placeId,
      matchedSubElementId: matchedSubElementId,
      userNote: userNote,
      narrationId: narrationId,
    ).toMap());
  }
}

/// Offline stub (`STUB_SNAP=true`): no AI at all. Identify always asks
/// "Is this...?"; narration is the fact card; corrections are still saved.
class StubSnapService implements SnapService {
  StubSnapService({required this._db, required this._uid});

  final Db _db;
  final String? Function() _uid;

  @override
  Future<IdentifyResult> identify({required Uint8List image, required List<SubElement> candidates, String? hint}) async =>
      const IdentifyResult(IdentifyOutcome.none);

  @override
  Future<NarrationResult> narrate({required SubElement subElement, required String lang, required NarrationDepth depth}) async {
    final text = factCardText(subElement, lang);
    return NarrationResult(
      id: DocIds.narration(subElement.id, lang, depth.name),
      text: text,
      lang: lang,
      depth: depth,
      source: NarrationSource.factCard,
      fallback: text.isEmpty ? NarrationFallback.noFacts : NarrationFallback.aiFailed,
    );
  }

  @override
  Future<void> reportWrongMatch({
    required String placeId,
    String? matchedSubElementId,
    required String userNote,
    String? narrationId,
  }) async {
    final uid = _uid();
    if (uid == null) throw StateError('signed out');
    await _db.corrections.add(Correction(
      uid: uid,
      placeId: placeId,
      matchedSubElementId: matchedSubElementId,
      userNote: userNote,
      narrationId: narrationId,
    ).toMap());
  }
}

/// The Snap service the app uses: Gemini, or the stub when [stub] is set.
SnapService buildSnapService({
  required GeminiClient gemini,
  required Db db,
  required LocalCache cache,
  required String? Function() uid,
  bool stub = useStubSnap,
}) =>
    stub ? StubSnapService(db: db, uid: uid) : GeminiSnapService(gemini: gemini, db: db, cache: cache, uid: uid);
