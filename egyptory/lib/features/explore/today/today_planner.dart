import 'dart:typed_data';

import 'package:firebase_ai/firebase_ai.dart' show Schema;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:latlong2/latlong.dart';

import '../../../core/firestore/converters.dart';
import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';
import '../../../core/services/gemini_client.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/osrm_service.dart';
import '../../planner/gemini_planner_service.dart';
import '../../planner/planner_service.dart';
import '../../planner/route_optimizer.dart';
import '../../planner/taste_picker.dart';
import '../../snap/gemini_snap_service.dart' show AiUsageCounter;
import '../data/places_repository.dart';
import 'today_logic.dart';

/// OWNER: Rana Ali. "Explore today" planning: the one-day route from a start
/// point, through the SAME planner the trips use (no second planner).
///
/// Code decides facts (candidates in the city, opening hours, OSRM distances,
/// areas, the first stop nearest the start, the featured restaurant rule for
/// lunch, the time budget); Gemini only picks taste fit and writes the one
/// sentence reason per stop. Any AI failure (or the daily limit) gives the
/// code plan, with no reasons. [TodayPlanner.plan] never throws.

/// What to plan.
class TodayRequest {
  const TodayRequest({
    required this.cityId,
    required this.start,
    required this.inputs,
    required this.now,
    this.avoidPlaceIds = const [],
  });

  final String cityId;
  final TodayStart start;
  final TodayInputs inputs;

  /// "Today": the day whose opening hours count.
  final DateTime now;

  /// Places the plan must not use again (Replan: the previous stops).
  final List<String> avoidPlaceIds;
}

/// One stop of the answer with its leg and where it is.
class TodayStop {
  const TodayStop({required this.stop, required this.scheduled, required this.legMeters});

  final Stop stop;
  final ScheduledStop scheduled;

  Place get place => scheduled.place;

  /// Road metres from the previous stop (the start for the first one).
  final int legMeters;

  /// Minutes on the road from the previous stop (or the start).
  int get legMinutes => scheduled.travelMinFromPrev;
  bool get legTaxi => scheduled.taxi;
  bool get hasReason => stop.reason != null && stop.reason!.isNotEmpty;
}

/// A planned day.
class TodayResult {
  const TodayResult({
    this.stops = const [],
    this.startMinute = 0,
    this.aiFailed = false,
    this.usedGemini = false,
  });

  final List<TodayStop> stops;
  final int startMinute;

  /// The AI was asked, and the code plan answered instead (no reasons).
  final bool aiFailed;

  /// Gemini picked the places and wrote the reasons.
  final bool usedGemini;

  bool get isEmpty => stops.isEmpty;

  /// When the last stop ends.
  int get endMinute => stops.isEmpty ? startMinute : stops.last.scheduled.leaveMin;

  /// From the start time to the end of the last stop.
  int get totalMinutes => endMinute - startMinute;

  int get travelMinutes => stops.fold(0, (a, s) => a + s.legMinutes);
  int get totalMeters => stops.fold(0, (a, s) => a + s.legMeters);
  List<String> get placeIds => [for (final s in stops) s.place.id];
}

/// Counts one AI call per request against the daily allowance (the same
/// `aiUsage` counter as Snap and Listen), and refuses at the limit: the
/// planner's pickers and reasoner treat that like any failure.
class CountedGeminiClient extends GeminiClient {
  CountedGeminiClient(this._inner, this._usage);

  final GeminiClient _inner;
  final AiUsageCounter _usage;

  Future<void> _take() async {
    if (!await _usage.tryTake()) throw const AiLimitReached();
  }

  @override
  Future<String> text(String prompt, {String? system, double temperature = 0.3}) async {
    await _take();
    return _inner.text(prompt, system: system, temperature: temperature);
  }

  @override
  Future<Map<String, dynamic>> json(
    String prompt, {
    required Schema schema,
    String? system,
    double temperature = 0.2,
    List<({Uint8List bytes, String mimeType})> images = const [],
  }) async {
    await _take();
    return _inner.json(prompt, schema: schema, system: system, temperature: temperature, images: images);
  }
}

class AiLimitReached implements Exception {
  const AiLimitReached();

  @override
  String toString() => 'AiLimitReached: the daily AI allowance is used up';
}

class TodayPlanner {
  /// `ai` is the Gemini planner (null: no AI at all, as with STUB_PLANNER);
  /// `code` is the planner whose picker is plain code.
  TodayPlanner({this._ai, required this._code});

  final GeminiPlannerService? _ai;
  final GeminiPlannerService _code;

  /// Plans [r]. Never throws; an empty result means nothing could be planned.
  Future<TodayResult> plan(TodayRequest r) async {
    final request = PlanRequest(
      trip: todayTrip(cityId: r.cityId, now: r.now, moods: r.inputs.moods),
      dayIndex: 0,
      startPoint: r.start.point,
      moodTags: moodTags(r.inputs.moods),
      timeBudgetMin: r.inputs.budgetMin,
      startMinute: r.inputs.startMinute,
      avoidPlaceIds: r.avoidPlaceIds,
    );

    final ai = _ai;
    PlanDebug? debug;
    var aiFailed = false;
    if (ai != null) {
      try {
        debug = await ai.generateDetailed(request);
        // The picker fell back to code (timeout, bad reply, daily limit...).
        aiFailed = debug.stops.isNotEmpty && debug.source != PickSource.gemini;
        if (debug.stops.isEmpty) debug = null;
      } catch (e) {
        debugPrint('Explore today: AI planner failed: $e');
        aiFailed = true;
      }
    }
    if (debug == null) {
      try {
        debug = await _code.generateDetailed(request);
      } catch (e) {
        debugPrint('Explore today: code planner failed: $e');
        return const TodayResult();
      }
      aiFailed = ai != null && debug.stops.isNotEmpty;
    }
    if (debug.stops.isEmpty) return TodayResult(startMinute: r.inputs.startMinute);

    // Reasons only when Gemini made the picks; a code plan shows none.
    final usedGemini = debug.source == PickSource.gemini;
    final legs = await _legMeters(r.start.point, debug.scheduled);
    return TodayResult(
      startMinute: r.inputs.startMinute,
      aiFailed: aiFailed,
      usedGemini: usedGemini,
      stops: [
        for (var i = 0; i < debug.stops.length; i++)
          TodayStop(
            stop: debug.stops[i],
            scheduled: debug.scheduled[i],
            legMeters: legs[i],
          ),
      ],
    );
  }

  /// Road metres of each leg: start to the first stop, then stop to stop. They
  /// come from the planner's distance cache (the same OSRM answer the route
  /// was ordered with); a leg it can't give is the straight line.
  Future<List<int>> _legMeters(LatLng start, List<ScheduledStop> stops) async {
    final points = [start, for (final s in stops) latLngFromGeo(s.place.location)];
    List<List<int>>? matrix;
    try {
      matrix = await (_ai ?? _code).matrixCache.call(points);
    } catch (_) {}
    return [
      for (var i = 0; i < stops.length; i++)
        if (matrix != null && matrix.length == points.length) matrix[i][i + 1] else Geo.meters(points[i], points[i + 1]).round(),
    ];
  }
}

/// The app's wiring: Gemini counted against the daily limit, OSRM from the
/// shared service. With [stub] there is no AI at all (STUB_PLANNER).
TodayPlanner buildTodayPlanner({
  required PlacesRepository places,
  required GeminiClient gemini,
  required OsrmService osrm,
  required Db db,
  required String? Function() uid,
  bool Function()? isPremium,
  bool stub = false,
}) =>
    TodayPlanner(
      ai: stub
          ? null
          : GeminiPlannerService.fromServices(
              places: places,
              gemini: CountedGeminiClient(gemini, AiUsageCounter(db: db, uid: uid)),
              osrm: osrm,
              isPremium: isPremium,
            ),
      code: GeminiPlannerService(places: places, picker: CodeTastePicker(), checkedMatrix: osrm.roadDistances, isPremium: isPremium),
    );
