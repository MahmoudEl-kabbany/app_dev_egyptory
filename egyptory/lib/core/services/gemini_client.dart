import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_ai/firebase_ai.dart';

import '../config/app_config.dart';

/// Thin wrapper around Gemini Flash through Firebase AI Logic.
/// The API key lives on Firebase's servers and App Check protects it, so NO
/// key is ever in the app or the repo.
///
/// Owner: Rana (AI). Everyone who needs AI goes through one of Rana's
/// services (PlannerService, MatchingService, SnapService,
/// ReviewSummaryService), not through this class directly.
///
/// Rule from the proposal: code handles geography, time and hard rules; the
/// model handles taste and words; every factual claim comes from our data.
class GeminiClient {
  GeminiClient({String model = AppConfig.geminiModel}) : _modelName = model;

  final String _modelName;

  GenerativeModel _model({double? temperature, Schema? schema, String? system}) =>
      FirebaseAI.googleAI().generativeModel(
        model: _modelName,
        systemInstruction: system == null ? null : Content.system(system),
        generationConfig: GenerationConfig(
          temperature: temperature,
          responseMimeType: schema == null ? null : 'application/json',
          responseSchema: schema,
        ),
      );

  /// Plain text generation (narration, one-line match reasons, summaries).
  Future<String> text(
    String prompt, {
    String? system,
    double temperature = AppConfig.narrationTemperature,
  }) async {
    final res = await _model(temperature: temperature, system: system).generateContent([Content.text(prompt)]);
    return res.text?.trim() ?? '';
  }

  /// Structured output: the response is JSON matching [schema]. Use an enum
  /// schema for IDs so the model can only pick from OUR candidate list:
  ///
  /// ```dart
  /// final schema = Schema.object(properties: {
  ///   'subElementId': Schema.enumString(enumValues: [...candidateIds, 'none']),
  ///   'confidence': Schema.number(),
  /// });
  /// ```
  Future<Map<String, dynamic>> json(
    String prompt, {
    required Schema schema,
    String? system,
    double temperature = 0.2,
    List<({Uint8List bytes, String mimeType})> images = const [],
  }) async {
    final parts = <Part>[
      TextPart(prompt),
      for (final img in images) InlineDataPart(img.mimeType, img.bytes),
    ];
    final res = await _model(temperature: temperature, schema: schema, system: system)
        .generateContent([Content.multi(parts)]);
    final raw = res.text ?? '{}';
    return jsonDecode(raw) as Map<String, dynamic>;
  }
}
