import 'dart:async';
import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart' show Schema;
import 'package:flutter/foundation.dart' show debugPrint;

import '../../core/models/models.dart';
import '../../core/services/gemini_client.dart';
import 'route_optimizer.dart' show ScheduledStop;
import 'taste_picker.dart' show GeminiCall, trimText;

/// Switches the AI reason line off everywhere. Default on.
const bool stopReasonsEnabled = true;

/// How long Gemini gets to write the reasons; after that the plan goes out
/// without them.
const Duration stopReasonsTimeout = Duration(seconds: 6);

/// A reason is at most this many characters (the prompt asks for 18 words).
const int maxReasonChars = 140;

/// The reasons for a plan's stops, or why there are none. Never both.
class ReasonResult {
  const ReasonResult.ok(this.reasons) : failure = null;
  const ReasonResult.none(this.failure) : reasons = const {};

  /// placeId -> one sentence.
  final Map<String, String> reasons;

  /// Why there are no reasons (a failure, or a reason it was skipped).
  final String? failure;

  bool get hasReasons => reasons.isNotEmpty;
}

/// Why a reasons reply was refused.
class ReasonsRejected implements Exception {
  const ReasonsRejected(this.kind, this.message);

  /// `unparseable`, `unknown id`, `duplicate`, `empty reason`, `too long` or `missing stop`.
  final String kind;
  final String message;

  @override
  String toString() => 'ReasonsRejected($kind): $message';
}

/// ONE extra Gemini call after the plan is final: a short reason per stop.
///
/// The model only writes words. Everything it is told (ids, names, types, tags,
/// start times, the group's tastes) was decided by code, and it cannot change
/// the order or the stops: any problem with the reply means NO reasons at all,
/// never partial ones, and never an exception.
class StopReasoner {
  StopReasoner({required this.call, this.timeout = stopReasonsTimeout, this.enabled = stopReasonsEnabled});

  /// Uses the app's [GeminiClient] (same model setup as the picker, temperature 0.2).
  StopReasoner.withClient(GeminiClient client, {Duration timeout = stopReasonsTimeout, bool enabled = stopReasonsEnabled})
      : this(call: (prompt, schema) async => jsonEncode(await client.json(prompt, schema: schema)), timeout: timeout, enabled: enabled);

  /// The model call; injected so tests never touch the network.
  final GeminiCall call;
  final Duration timeout;
  final bool enabled;

  /// Never throws.
  Future<ReasonResult> explain({
    required List<ScheduledStop> stops,
    required List<String> tastes,
    required List<String> conflicts,
  }) async {
    if (!enabled) return const ReasonResult.none('skipped: reasons are switched off');
    if (stops.isEmpty) return const ReasonResult.none('skipped: no stops');
    String? reply;
    String failure;
    try {
      final ids = [for (final s in stops) s.place.id];
      reply = await call(buildReasonsPrompt(stops, tastes, conflicts), reasonsSchema(ids)).timeout(timeout);
      return ReasonResult.ok(validateReasons(reply, ids));
    } on TimeoutException {
      failure = 'timeout (no reply within ${timeout.inSeconds > 0 ? '${timeout.inSeconds}s' : '${timeout.inMilliseconds}ms'})';
    } on ReasonsRejected catch (e) {
      failure = 'invalid reply (${e.kind}: ${e.message}); raw reply: ${trimText(reply ?? '')}';
    } catch (e) {
      failure = 'exception ${e.runtimeType}: ${trimText('$e')}';
    }
    debugPrint('AI reasons failed: $failure');
    return ReasonResult.none(failure);
  }
}

/// `{"reasons": [{"id": <one of the stop ids>, "reason": string}, ...]}`, one per stop.
Schema reasonsSchema(List<String> stopIds) => Schema.object(
      properties: {
        'reasons': Schema.array(
          items: Schema.object(
            properties: {
              'id': Schema.enumString(enumValues: stopIds),
              'reason': Schema.string(),
            },
          ),
          minItems: stopIds.length,
          maxItems: stopIds.length,
        ),
      },
    );

/// Only facts the code already decided: per stop `id | name | type | tags | start
/// time | featured`, then the group's tastes and where it disagrees.
String buildReasonsPrompt(List<ScheduledStop> stops, List<String> tastes, List<String> conflicts) {
  final lines = [
    for (final s in stops)
      [
        s.place.id,
        s.place.nameEn,
        s.place.type.name,
        s.place.tags.join(', '),
        _hm(s.startMin),
        s.place.featured ? 'featured' : 'regular',
      ].join(' | '),
  ];
  return [
    'You are writing one short reason for each stop of a group day trip in Egypt.',
    'The plan is already decided. Do not change, reorder or add stops.',
    'Stops (id | name | type | tags | start | featured):',
    ...lines,
    '',
    'The group\'s tastes: ${tastes.isEmpty ? 'none given' : tastes.join(', ')}.',
    if (conflicts.isNotEmpty) 'Where the group disagrees: ${conflicts.join('; ')}.',
    '',
    'For EACH stop write ONE friendly, specific sentence of at most 18 words saying why it fits the group\'s tastes.',
    'Use only the facts above. Do not invent anything about the place.',
    'Do not mention times, distances, prices or opening hours.',
    'A stop marked featured is a featured restaurant: never hide that, and never call it the best or only choice.',
    'Return one entry per stop, with the id written exactly as in the list.',
  ].join('\n');
}

/// Parses and checks a Gemini [reply] for the stops [stopIds]. Throws
/// [ReasonsRejected] unless it parses, every id is a stop, none repeats, every
/// stop has one, and each reason is non-empty and at most [maxReasonChars].
Map<String, String> validateReasons(String reply, List<String> stopIds) {
  final Object? decoded;
  try {
    decoded = jsonDecode(reply);
  } on FormatException catch (e) {
    throw ReasonsRejected('unparseable', 'not valid JSON (${e.message})');
  }
  final raw = decoded is Map<String, dynamic> ? decoded['reasons'] : decoded;
  if (raw is! List) throw const ReasonsRejected('unparseable', 'the reply has no list of reasons');

  final known = stopIds.toSet();
  final out = <String, String>{};
  for (final item in raw) {
    if (item is! Map || item['id'] is! String || item['reason'] is! String) {
      throw const ReasonsRejected('unparseable', 'an entry is not {"id": string, "reason": string}');
    }
    final id = item['id'] as String;
    final reason = (item['reason'] as String).trim();
    if (!known.contains(id)) throw ReasonsRejected('unknown id', 'not a stop: $id');
    if (out.containsKey(id)) throw ReasonsRejected('duplicate', 'two reasons for $id');
    if (reason.isEmpty) throw ReasonsRejected('empty reason', 'empty reason for $id');
    if (reason.length > maxReasonChars) throw ReasonsRejected('too long', '${reason.length} characters for $id');
    out[id] = reason;
  }
  for (final id in stopIds) {
    if (!out.containsKey(id)) throw ReasonsRejected('missing stop', 'no reason for $id');
  }
  return out;
}

/// THE one place that decides where a reason is stored. `Stop` (core/models, not
/// ours) has no field for it, so the reason is the FIRST LINE of `Stop.note`,
/// followed by a newline and the existing notes (taxi, heat, featured, wait),
/// which are on one line separated by " · ". Moving to a dedicated field later
/// means changing only this function.
Stop attachReason(Stop stop, String reason) => Stop(
      id: stop.id,
      dayIndex: stop.dayIndex,
      order: stop.order,
      placeId: stop.placeId,
      placeName: stop.placeName,
      startTime: stop.startTime,
      durationMin: stop.durationMin,
      walkMinFromPrev: stop.walkMinFromPrev,
      proposedBy: stop.proposedBy,
      isFeatured: stop.isFeatured,
      boostCount: stop.boostCount,
      vetoCount: stop.vetoCount,
      note: stop.note == null ? reason : '$reason\n${stop.note}',
    );

String _hm(int minutes) => '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';
