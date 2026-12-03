import 'dart:typed_data';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:latlong2/latlong.dart';

import '../../core/models/models.dart';

/// Result of identifying what the user photographed (proposal 4B).
class SnapMatch {
  final Place place;
  final SubElement? subElement; // null = "none" → ask the user
  final double confidence; // 0..1; below threshold → "Is this the hall or the sanctuary?"
  final List<SubElement> alternatives; // suggestion chips
  const SnapMatch({required this.place, this.subElement, this.confidence = 0, this.alternatives = const []});
}

/// OWNER: Rana Ali. Snap and Listen pipeline:
///  1. GPS → nearby places (PlacesRepository.nearby)
///  2. photo + candidate sub-elements → Gemini structured output whose ID can
///     ONLY be one of our candidate IDs or "none", plus confidence
///  3. optional typed/spoken hint or tapped chip disambiguates
///  4. narration: fact card (RAG) → Gemini at low temperature → cached in
///     `narrations` → read aloud with flutter_tts
/// Daily snap limit: AppConfig.dailySnapLimit (aiUsage/{uid_yyyymmdd}).
abstract class SnapService {
  Future<SnapMatch?> identify({required Uint8List jpeg, required LatLng position, String? hint});
  Future<String> narrate({required Place place, SubElement? subElement, required String lang, NarrationDepth depth});
}

/// Thin flutter_tts wrapper for Arabic / English narration.
class NarrationPlayer {
  NarrationPlayer([FlutterTts? tts]) : _tts = tts ?? FlutterTts();
  final FlutterTts _tts;

  Future<void> speak(String text, {required String lang}) async {
    await _tts.setLanguage(lang == 'ar' ? 'ar-EG' : 'en-US');
    await _tts.setSpeechRate(0.5);
    await _tts.speak(text);
  }

  Future<void> stop() => _tts.stop();
}
