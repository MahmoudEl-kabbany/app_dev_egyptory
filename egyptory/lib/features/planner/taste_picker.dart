import 'dart:async';
import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart' show Schema;
import 'package:flutter/foundation.dart' show debugPrint;

import '../../core/models/models.dart';
import '../../core/services/gemini_client.dart';
import 'candidates.dart';
import 'route_optimizer.dart' show paceStopCap;

/// The most restaurants and cafes in one day's picks.
const int maxMealPicks = 2;

/// How long Gemini gets before the code picker takes over.
const Duration geminiPickTimeout = Duration(seconds: 8);

/// Who produced a pick.
enum PickSource { gemini, code }

/// What the picker is asked to choose.
class PickRequest {
  PickRequest({
    required this.candidates,
    this.mergedTastes = const [],
    this.conflicts = const [],
    required this.pace,
    int? count,
  }) : count = count ?? paceStopCap[pace] ?? 5;

  final List<Candidate> candidates;
  final List<String> mergedTastes;
  final List<String> conflicts;
  final Pace pace;

  /// How many places to choose: the pace cap (slow 4, medium 5, fast 6).
  final int count;

  /// [count] limited by what there is to choose from.
  int get target => count < candidates.length ? count : candidates.length;
}

class PickResult {
  const PickResult(this.ids, this.source, {this.fallbackReason, this.candidatesSent, this.prompt});

  /// Place ids, most important first.
  final List<String> ids;
  final PickSource source;

  /// Why Gemini did not make this pick (forced, timeout, exception, invalid
  /// reply); null when Gemini picked or was never involved.
  final String? fallbackReason;

  /// How many candidates were offered to the picker.
  final int? candidatesSent;

  /// The full prompt sent to Gemini; null when no prompt was built.
  final String? prompt;

  PickResult withDiagnostics({String? fallbackReason, int? candidatesSent, String? prompt}) => PickResult(
        ids,
        source,
        fallbackReason: fallbackReason ?? this.fallbackReason,
        candidatesSent: candidatesSent ?? this.candidatesSent,
        prompt: prompt ?? this.prompt,
      );
}

/// [text] cut to [max] characters (with an ellipsis when cut).
String trimText(String text, [int max = 300]) => text.length > max ? '${text.substring(0, max)}…' : text;

/// The diagnostics as plain text, for the debug tile and the console.
String describeFallback(PickResult r) {
  final b = StringBuffer('Gemini fallback reason: ${r.fallbackReason ?? 'none (Gemini picked)'}');
  if (r.candidatesSent != null) b.write('\nCandidates sent to Gemini: ${r.candidatesSent}');
  b.write('\nPrompt (first 200 chars): ${r.prompt == null ? '(no prompt was sent)' : trimText(r.prompt!, 200)}');
  return b.toString();
}

/// Why a Gemini reply was refused. Still a [FormatException] for callers that
/// only care that it was bad.
class PickRejected implements FormatException {
  const PickRejected(this.kind, this.message);

  /// `unparseable`, `unknown id`, `duplicate` or `wrong count`.
  final String kind;
  @override
  final String message;
  @override
  int? get offset => null;
  @override
  dynamic get source => null;

  @override
  String toString() => 'PickRejected($kind): $message';
}

/// Chooses WHICH of the candidate places make today's plan, most important
/// first. It never orders them geographically: the route optimizer does that.
abstract class TastePicker {
  Future<PickResult> pickWithSource(PickRequest request);

  /// Place ids in priority order. Never throws.
  Future<List<String>> pick(PickRequest request) async => (await pickWithSource(request)).ids;
}

/// Deterministic picker: the best-scoring candidates, with at most
/// [maxMealPicks] restaurants and cafes, and at least one when there is one
/// and the day has room for it (count >= 4).
class CodeTastePicker extends TastePicker {
  @override
  Future<PickResult> pickWithSource(PickRequest request) async => PickResult(_pick(request), PickSource.code);

  List<String> _pick(PickRequest request) {
    final count = request.count;
    if (count <= 0 || request.candidates.isEmpty) return const [];
    final ranked = [...request.candidates]..sort(_byScore);

    final chosen = <Candidate>[];
    var meals = 0;
    for (final c in ranked) {
      if (chosen.length >= count) break;
      if (c.isMeal) {
        if (meals >= maxMealPicks) continue;
        meals++;
      }
      chosen.add(c);
    }

    // A day with room for it should have a meal.
    if (count >= 4 && meals == 0) {
      final meal = ranked.where((c) => c.isMeal).firstOrNull;
      if (meal != null) {
        if (chosen.length >= count) chosen.removeLast();
        chosen.add(meal);
      }
    }
    chosen.sort(_byScore);
    return [for (final c in chosen) c.place.id];
  }

  static int _byScore(Candidate a, Candidate b) {
    final byScore = b.score.compareTo(a.score);
    return byScore != 0 ? byScore : a.place.id.compareTo(b.place.id);
  }
}

/// One Gemini call: the prompt and the response schema in, the reply text out.
typedef GeminiCall = Future<String> Function(String prompt, Schema schema);

/// Asks Gemini to choose, with structured output so it can only name our ids.
/// Any problem (error, timeout, a reply that does not check out) is swallowed
/// and [fallback] answers instead, so the planner never waits on or fails with
/// the model.
class GeminiTastePicker extends TastePicker {
  GeminiTastePicker({required this.call, TastePicker? fallback, this.timeout = geminiPickTimeout})
      : _fallback = fallback ?? CodeTastePicker();

  /// Uses the app's [GeminiClient] (Firebase AI Logic, model from
  /// `AppConfig.geminiModel`, temperature 0.2).
  GeminiTastePicker.withClient(GeminiClient client, {TastePicker? fallback, Duration timeout = geminiPickTimeout})
      : this(call: (prompt, schema) async => jsonEncode(await client.json(prompt, schema: schema)), fallback: fallback, timeout: timeout);

  /// The model call; injected so tests never touch the network.
  final GeminiCall call;
  final TastePicker _fallback;
  final Duration timeout;

  @override
  Future<PickResult> pickWithSource(PickRequest request) async {
    String? reason;
    String? prompt;
    if (request.target <= 0) {
      reason = 'nothing to choose from (no candidates)';
    } else {
      String? reply;
      try {
        final ids = [for (final c in request.candidates) c.place.id];
        prompt = buildPickPrompt(request);
        reply = await call(prompt, pickSchema(ids, request.target)).timeout(timeout);
        return PickResult(validatePick(reply, request), PickSource.gemini, candidatesSent: request.candidates.length, prompt: prompt);
      } on TimeoutException {
        reason = 'timeout (no reply within ${timeout.inSeconds}s)';
      } on PickRejected catch (e) {
        reason = 'invalid reply (${e.kind}: ${e.message}); raw reply: ${trimText(reply ?? '')}';
      } catch (e) {
        reason = 'exception ${e.runtimeType}: ${trimText('$e')}';
      }
    }
    PickResult result;
    try {
      result = await _fallback.pickWithSource(request);
    } catch (_) {
      result = const PickResult([], PickSource.code);
    }
    result = result.withDiagnostics(fallbackReason: reason, candidatesSent: request.candidates.length, prompt: prompt);
    debugPrint(describeFallback(result));
    return result;
  }

  /// The response shape: `{"ids": [<candidate id>, ...]}`, each id restricted to ours.
  static Schema pickSchema(List<String> candidateIds, int count) => Schema.object(
        properties: {
          'ids': Schema.array(
            items: Schema.enumString(enumValues: candidateIds),
            minItems: count > 1 ? count - 1 : 1,
            maxItems: count,
          ),
        },
      );
}

/// One line per candidate: `id | name | type | tags | era | minutes | outdoor`.
String buildPickPrompt(PickRequest r) {
  final target = r.target;
  final lines = [
    for (final c in r.candidates)
      [
        c.place.id,
        c.place.nameEn,
        c.place.type.name,
        c.place.tags.join(', '),
        c.place.eras.join(', '),
        '${c.place.avgVisitMin} min',
        c.place.outdoor ? 'outdoor' : 'indoor',
      ].join(' | '),
  ];
  return [
    'You are choosing places for one day of a group trip in Egypt.',
    'Candidates (id | name | type | tags | era | minutes | outdoor):',
    ...lines,
    '',
    'The group\'s tastes: ${r.mergedTastes.isEmpty ? 'none given' : r.mergedTastes.join(', ')}.',
    if (r.conflicts.isNotEmpty) 'Where the group disagrees: ${r.conflicts.join('; ')}.',
    'The pace allows $target places.',
    '',
    'Choose exactly $target ids from the candidates that best match the tastes.',
    'Mix sights, and choose at most $maxMealPicks restaurants or cafes.',
    'Order them by priority, most important first.',
    'Return ids only, exactly as written in the list. Do not order them by distance or check opening hours.',
  ].join('\n');
}

/// Parses and checks a Gemini [reply]. Returns the ids, or throws if the reply
/// is not valid JSON, names an id that is not a candidate, repeats an id, or has
/// the wrong number of ids (the target or one fewer).
List<String> validatePick(String reply, PickRequest r) {
  final Object? decoded;
  try {
    decoded = jsonDecode(reply);
  } on FormatException catch (e) {
    throw PickRejected('unparseable', 'not valid JSON (${e.message})');
  }
  final raw = decoded is Map<String, dynamic> ? decoded['ids'] : decoded;
  if (raw is! List) throw const PickRejected('unparseable', 'the reply has no list of ids');
  final ids = [
    for (final id in raw)
      if (id is String) id else throw PickRejected('unparseable', 'not an id: $id'),
  ];
  final known = {for (final c in r.candidates) c.place.id};
  final target = r.target;
  final min = target > 1 ? target - 1 : 1;
  if (ids.length < min || ids.length > target) {
    throw PickRejected('wrong count', 'expected $min-$target ids, got ${ids.length}');
  }
  if (ids.toSet().length != ids.length) throw const PickRejected('duplicate', 'the reply repeats an id');
  for (final id in ids) {
    if (!known.contains(id)) throw PickRejected('unknown id', 'unknown id: $id');
  }
  return ids;
}

/// Tries [primary] and, if it throws, answers with [fallback]. The result says
/// who produced it, for the debug screen.
class FallbackTastePicker extends TastePicker {
  FallbackTastePicker(this.primary, this.fallback);

  final TastePicker primary;
  final TastePicker fallback;

  /// Who produced the last pick; null before the first.
  PickSource? lastSource;

  @override
  Future<PickResult> pickWithSource(PickRequest request) async {
    PickResult result;
    try {
      result = await primary.pickWithSource(request);
    } catch (e) {
      try {
        result = (await fallback.pickWithSource(request))
            .withDiagnostics(fallbackReason: 'exception ${e.runtimeType}: ${trimText('$e')}', candidatesSent: request.candidates.length);
      } catch (_) {
        result = const PickResult([], PickSource.code);
      }
      debugPrint(describeFallback(result));
    }
    lastSource = result.source;
    return result;
  }
}
