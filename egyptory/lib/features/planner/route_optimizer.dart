import 'package:latlong2/latlong.dart';

import '../../core/firestore/converters.dart';
import '../../core/models/models.dart';
import '../../core/services/location_service.dart';
import '../../core/services/osrm_service.dart';

// ---- Tunables. Everything is minutes since midnight unless noted. -----------

/// A day starts at 09:00 unless the caller says otherwise (e.g. "Rebuild from here").
const int defaultStartMinute = 9 * 60;

/// Nothing may finish after 21:30.
const int dayEndMinute = 21 * 60 + 30;

/// A leg that takes longer than this on foot is a taxi leg.
const int taxiWalkThresholdMin = 20;

/// A taxi hop longer than this is never accepted: an order that contains one
/// is infeasible, like a closed place.
const int maxTaxiHopMinutes = 45;

/// The note for a place dropped because no order can reach it within
/// [maxTaxiHopMinutes].
const String tooFarNote = 'Too far for a day plan';

/// Taxi minutes = [taxiBaseMin] + ceil(meters / [taxiMetersPerMin]).
const int taxiBaseMin = 5;
const int taxiMetersPerMin = 500;

/// Outdoor visits should stay out of 11:00-16:00.
const int heatStartMinute = 11 * 60;
const int heatEndMinute = 16 * 60;

/// A restaurant should START inside lunch (12:00-14:30) or dinner (18:30-21:00).
/// Both ends are inclusive.
const int lunchStartMinute = 12 * 60;
const int lunchEndMinute = 14 * 60 + 30;
const int dinnerStartMinute = 18 * 60 + 30;
const int dinnerEndMinute = 21 * 60;

/// A restaurant starting at or before this counts as lunch, after it as dinner
/// (halfway between the two slots, 16:30), so two restaurants can't both be "lunch".
const int mealSplitMinute = (lunchEndMinute + dinnerStartMinute) ~/ 2;

/// Legs longer than this are discouraged (zig-zag), even when they are taxis.
const int longLegMeters = 2500;

/// Two places are in the same AREA when a chain of places, each within this
/// many meters (straight line) of the next, connects them. In Luxor this
/// separates the West Bank sites from the East Bank ones.
const int areaLinkMeters = 3500;

/// Every switch between areas beyond the minimum needed to visit all the areas
/// of a plan costs this much. The minimum (areas - 1) is free.
///
/// Why 500 and not 60: heat costs [heatPenaltyPerMinute] (5) per minute, so one
/// 150 minute outdoor visit moved out of 11:00-16:00 saves up to 750, far more
/// than the 35-45 minutes of a taxi crossing plus 2 x 60. On the Luxor seed, of
/// all 792 five-place picks, 161 still crossed the Nile more than needed at 60,
/// 33 at 150, 3 at 300, 2 at 400, and none at 450 or more.
const int areaSwitchPenalty = 500;

/// Score = travel + waiting + the penalties below. Lowest wins.
const int heatPenaltyPerMinute = 5; // per minute of an outdoor visit inside 11:00-16:00
const int mealPenaltyPerMinute = 2; // per minute a restaurant starts outside a meal slot
const int longLegPenalty = 10; // per leg over [longLegMeters]

/// A restaurant that arrives early may idle until its meal slot opens. Idling
/// is much cheaper than starting off-slot ([mealPenaltyPerMinute]), but never
/// free, and capped per stop.
const double mealWaitCostPerMinute = 0.3;
const int maxMealIdleMinutes = 120;

/// Stops per day by pace. The model has slow / medium / fast.
const Map<Pace, int> paceStopCap = {Pace.slow: 4, Pace.medium: 5, Pace.fast: 6};

const String heatNote = 'Hot hours, bring water';

/// Pairwise ROAD distances in meters between [points] (row = from, column = to).
typedef DistanceMatrix = Future<List<List<int>>> Function(List<LatLng> points);

/// One stop of the day, with its timeline.
class ScheduledStop {
  const ScheduledStop({
    required this.place,
    required this.arriveMin,
    required this.startMin,
    required this.leaveMin,
    required this.travelMinFromPrev,
    this.taxi = false,
    this.note,
    this.area = 0,
  });

  final Place place;

  /// When you get there.
  final int arriveMin;

  /// When the visit begins: [arriveMin], or the opening time if you arrive early.
  final int startMin;

  /// [startMin] + the place's visit length.
  final int leaveMin;

  /// Minutes on the road from the previous stop (or from the start point; 0 for the first stop
  /// when there is no start point).
  final int travelMinFromPrev;
  final bool taxi;
  final String? note;

  /// The area (see [areaLinkMeters]) this stop is in, numbered from 0 in the
  /// order the plan's places were given.
  final int area;

  int get waitMin => startMin - arriveMin;
}

class OptimizedRoute {
  const OptimizedRoute({this.stops = const [], this.droppedPlaceIds = const [], this.notes = const []});

  final List<ScheduledStop> stops;

  /// Places that were asked for but could not be used, in picker order.
  final List<String> droppedPlaceIds;

  /// Human-readable reasons for the drops.
  final List<String> notes;
}

/// The area of each place: single-linkage clustering on straight-line distance
/// ([areaLinkMeters], inclusive). Areas are numbered from 0 by first appearance.
List<int> assignAreas(List<Place> places) {
  final n = places.length;
  final parent = List<int>.generate(n, (i) => i);
  int find(int i) => parent[i] == i ? i : parent[i] = find(parent[i]);
  final points = [for (final p in places) latLngFromGeo(p.location)];
  for (var i = 0; i < n; i++) {
    for (var j = i + 1; j < n; j++) {
      if (Geo.meters(points[i], points[j]) <= areaLinkMeters) parent[find(j)] = find(i);
    }
  }
  final ids = <int, int>{};
  return [for (var i = 0; i < n; i++) ids.putIfAbsent(find(i), () => ids.length)];
}

/// How many times consecutive stops of [stops] are in different areas.
int countAreaSwitches(List<ScheduledStop> stops) {
  var n = 0;
  for (var i = 1; i < stops.length; i++) {
    if (stops[i].area != stops[i - 1].area) n++;
  }
  return n;
}

/// Orders a day's places. PLAIN CODE, no AI: opening hours, walking and taxi
/// time, heat, meals and the end of the day decide the order.
///
/// The picker (Gemini or the tag-overlap fallback) decides WHICH places and
/// their priority: the first place in the list is the most important. This
/// class decides the order, and drops what cannot fit, lowest priority first.
class RouteOptimizer {
  RouteOptimizer({DistanceMatrix? matrix}) : _matrix = matrix ?? OsrmService().roadDistanceMatrix;

  final DistanceMatrix _matrix;

  /// [maxStops] overrides the pace's stop cap (the featured rule allows one more).
  ///
  /// Never throws. If the matrix fails it falls back to straight-line meters,
  /// and if anything else goes wrong it returns an empty route with a note.
  Future<OptimizedRoute> optimize({
    required List<Place> places,
    required DateTime day,
    int startMinute = defaultStartMinute,
    required Pace pace,
    LatLng? startPoint,
    int? maxStops,
  }) async {
    try {
      return await _optimize(places, day, startMinute, pace, startPoint, maxStops);
    } catch (_) {
      return OptimizedRoute(
        droppedPlaceIds: [for (final p in places) p.id],
        notes: const ['The route could not be planned.'],
      );
    }
  }

  Future<OptimizedRoute> _optimize(
    List<Place> requested,
    DateTime day,
    int startMinute,
    Pace pace,
    LatLng? startPoint,
    int? maxStops,
  ) async {
    // Same place twice from the picker: keep the first.
    final seen = <String>{};
    final places = [
      for (final p in requested)
        if (seen.add(p.id)) p,
    ];

    final reasons = <String, String>{}; // placeId -> why it was dropped
    final dayKey = OpeningHours.days[day.weekday - 1];

    // Rule 1: closed all day, or no window long enough for the visit.
    final open = <Place>[];
    for (final p in places) {
      final windows = p.hours.week[dayKey] ?? const <OpenWindow>[];
      if (windows.isEmpty) {
        reasons[p.id] = '${p.nameEn} is closed on ${_weekdayName(day.weekday)}s.';
      } else if (!windows.any((w) => w.close - w.open >= p.avgVisitMin)) {
        reasons[p.id] = '${p.nameEn} is never open long enough for a ${p.avgVisitMin} minute visit.';
      } else {
        open.add(p);
      }
    }

    // Rule 4: pace cap, keeping the first N in picker order.
    final cap = maxStops ?? paceStopCap[pace] ?? paceStopCap[Pace.medium]!;
    final kept = open.take(cap).toList();
    for (final p in open.skip(cap)) {
      reasons[p.id] = '${p.nameEn} was left out: the ${pace.name} pace allows $cap stops a day.';
    }

    var stops = <ScheduledStop>[];
    var matrix = <List<int>>[];
    if (kept.isNotEmpty) {
      matrix = await _loadMatrix(startPoint, kept);
      final hasStart = startPoint != null;

      // Hard cap on taxi hops: while no order of the places avoids a hop over
      // [maxTaxiHopMinutes], drop the farthest place.
      while (kept.isNotEmpty && !_Solver.hasReachableOrder(matrix, kept.length, hasStart)) {
        final far = _Solver.farthest(matrix, kept.length, hasStart);
        final gone = kept.removeAt(far);
        reasons[gone.id] = '${gone.nameEn}: $tooFarNote';
        final cut = far + (hasStart ? 1 : 0);
        matrix = [
          for (var i = 0; i < matrix.length; i++)
            if (i != cut) [for (var j = 0; j < matrix.length; j++) if (j != cut) matrix[i][j]],
        ];
      }
    }
    if (kept.isNotEmpty) {
      final solver = _Solver(
        places: kept,
        areas: assignAreas(kept), // once per call
        meters: matrix,
        hasStart: startPoint != null,
        dayKey: dayKey,
        startMinute: startMinute,
      );
      final result = solver.solve();
      stops = result.stops;
      for (final p in kept) {
        if (!result.usedIds.contains(p.id)) {
          reasons[p.id] = '${p.nameEn} did not fit the day (opening hours, meal times or the 21:30 finish).';
        }
      }
    }

    return OptimizedRoute(
      stops: stops,
      droppedPlaceIds: [for (final p in places) if (reasons.containsKey(p.id)) p.id],
      notes: [for (final p in places) if (reasons.containsKey(p.id)) reasons[p.id]!],
    );
  }

  /// Meters between [startPoint] (index 0, when given) and [kept]. A failing
  /// or malformed matrix is replaced by straight-line meters.
  Future<List<List<int>>> _loadMatrix(LatLng? startPoint, List<Place> kept) async {
    final points = [
      ?startPoint,
      for (final p in kept) latLngFromGeo(p.location),
    ];
    try {
      final m = await _matrix(points);
      final valid = m.length == points.length && m.every((row) => row.length == points.length);
      if (valid) return m;
    } catch (_) {
      // fall through to straight-line
    }
    return [
      for (final a in points) [for (final b in points) a == b ? 0 : Geo.meters(a, b).round()],
    ];
  }

  static String _weekdayName(int weekday) =>
      const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][weekday - 1];
}

// ---- The search -------------------------------------------------------------

class _Leg {
  const _Leg(this.meters, this.minutes, this.taxi);
  final int meters;
  final int minutes;
  final bool taxi;
}

class _Step {
  const _Step({
    required this.index,
    required this.arrive,
    required this.start,
    required this.leave,
    required this.leg,
    required this.heatMinutes,
  });
  final int index; // into the solver's places
  final int arrive;
  final int start;
  final int leave;
  final _Leg? leg;
  final int heatMinutes;
}

class _Placement {
  const _Placement(this.step, this.cost, this.slots);
  final _Step step;
  final double cost;
  final int slots;
}

class _Solution {
  const _Solution(this.stops, this.usedIds);
  final List<ScheduledStop> stops;
  final Set<String> usedIds;
}

/// Brute force over every order of a subset of at most 6 places (6! = 720),
/// with the timeline simulated step by step and branches cut as soon as they
/// are infeasible or already worse than the best order found.
class _Solver {
  _Solver({
    required this.places,
    required this.areas,
    required this.meters,
    required this.hasStart,
    required this.dayKey,
    required this.startMinute,
  }) : _legs = _buildLegs(meters);

  final List<Place> places;

  /// The area of each place (same index as [places]).
  final List<int> areas;
  final List<List<int>> meters;
  final bool hasStart;
  final String dayKey;
  final int startMinute;
  final List<List<_Leg>> _legs;

  static List<List<_Leg>> _buildLegs(List<List<int>> meters) => [
        for (final row in meters) [for (final d in row) _leg(d)],
      ];

  static _Leg _leg(int meters) {
    final walk = OsrmService.walkMinutesFromMeters(meters);
    if (walk > taxiWalkThresholdMin) {
      return _Leg(meters, taxiBaseMin + (meters / taxiMetersPerMin).ceil(), true);
    }
    return _Leg(meters, walk, false);
  }

  /// Matrix row/column of place [i].
  int _m(int i) => hasStart ? i + 1 : i;

  static bool _hopOk(List<List<int>> meters, int from, int to) {
    final leg = _leg(meters[from][to]);
    return !(leg.taxi && leg.minutes > maxTaxiHopMinutes);
  }

  /// Whether some order of the [n] places (matrix index 0 is the start point
  /// when [hasStart]) uses no taxi hop over [maxTaxiHopMinutes].
  static bool hasReachableOrder(List<List<int>> meters, int n, bool hasStart) {
    if (n == 0) return true;
    final off = hasStart ? 1 : 0;
    // reach[mask] = the set (bits) of places a valid order of `mask` can end at.
    final reach = List<int>.filled(1 << n, 0);
    for (var i = 0; i < n; i++) {
      if (!hasStart || _hopOk(meters, 0, i + off)) reach[1 << i] |= 1 << i;
    }
    for (var mask = 1; mask < (1 << n); mask++) {
      final ends = reach[mask];
      if (ends == 0) continue;
      for (var last = 0; last < n; last++) {
        if (ends & (1 << last) == 0) continue;
        for (var next = 0; next < n; next++) {
          if (mask & (1 << next) != 0) continue;
          if (_hopOk(meters, last + off, next + off)) reach[mask | (1 << next)] |= 1 << next;
        }
      }
    }
    return reach[(1 << n) - 1] != 0;
  }

  /// Index (among the [n] places) of the place farthest from the others (and
  /// from the start point): the largest total distance; the later one in
  /// picker order wins a tie.
  static int farthest(List<List<int>> meters, int n, bool hasStart) {
    final off = hasStart ? 1 : 0;
    var worst = 0;
    var worstTotal = -1;
    for (var i = 0; i < n; i++) {
      var total = 0;
      for (var j = 0; j < meters.length; j++) {
        if (j == i + off) continue;
        total += meters[i + off][j] + meters[j][i + off];
      }
      if (total >= worstTotal) {
        worst = i;
        worstTotal = total;
      }
    }
    return worst;
  }

  _Solution solve() {
    final n = places.length;
    // Rule 7 and 9: try to keep everything; if that is impossible, drop the
    // lowest-priority place whose removal makes the day work, then retry.
    for (final dropped in _dropOrder(n)) {
      final subset = [
        for (var i = 0; i < n; i++)
          if (!dropped.contains(i)) i,
      ];
      if (subset.isEmpty) break;
      final best = _bestOrder(subset);
      if (best != null) return _toSolution(best);
    }
    return const _Solution([], {});
  }

  /// Sets of indices to drop: none first, then one, then two... Within a size,
  /// dropping the latest (lowest priority) places comes first.
  static List<Set<int>> _dropOrder(int n) {
    final masks = [for (var m = 0; m < (1 << n); m++) m];
    List<int> indices(int mask) => [
          for (var i = n - 1; i >= 0; i--)
            if (mask & (1 << i) != 0) i,
        ];
    masks.sort((a, b) {
      final ia = indices(a), ib = indices(b);
      if (ia.length != ib.length) return ia.length.compareTo(ib.length);
      for (var k = 0; k < ia.length; k++) {
        if (ia[k] != ib[k]) return ib[k].compareTo(ia[k]); // larger index first
      }
      return 0;
    });
    return [for (final m in masks) indices(m).toSet()];
  }

  List<_Step>? _bestOrder(List<int> subset) {
    List<_Step>? best;
    var bestScore = double.infinity;
    final steps = <_Step>[];
    final used = <int>{};

    // A switch between areas is "extra" when it goes back to an area the day has
    // already been in: entering a new area is a needed switch (areas - 1 of
    // them), returning to one is not. Extras cost [areaSwitchPenalty].
    void dfs(int? prev, int? prevPlace, int time, double score, int slots, int seenAreas) {
      if (steps.length == subset.length) {
        if (score < bestScore) {
          bestScore = score;
          best = List.of(steps);
        }
        return;
      }
      for (final c in subset) {
        // `subset` is in picker order, so the first order found wins ties.
        if (used.contains(c)) continue;
        final extraSwitch = prevPlace != null && areas[c] != areas[prevPlace] && seenAreas & (1 << areas[c]) != 0;
        for (final next in _placements(c, prev, time, slots)) {
          final cost = score + next.cost + (extraSwitch ? areaSwitchPenalty : 0);
          if (cost >= bestScore) continue;
          used.add(c);
          steps.add(next.step);
          dfs(_m(c), c, next.step.leave, cost, next.slots, seenAreas | (1 << areas[c]));
          steps.removeLast();
          used.remove(c);
        }
      }
    }

    dfs(hasStart ? 0 : null, null, startMinute, 0, 0, 0);
    return best;
  }

  /// Every way to schedule place [c] after [prev]: at the earliest time it can
  /// start, and for a restaurant also waiting for its meal slot to open.
  List<_Placement> _placements(int c, int? prev, int time, int slots) {
    final place = places[c];
    final leg = prev == null ? null : _legs[prev][_m(c)];
    final arrive = time + (leg?.minutes ?? 0);

    // Rule 1: start and finish inside ONE window, waiting if we are early.
    final windows = [...?place.hours.week[dayKey]]..sort((a, b) => a.open.compareTo(b.open));
    final plain = _earliestStart(windows, place.avgVisitMin, arrive);
    if (plain == null) return const [];

    final out = <_Placement>[];
    void add(int start) {
      final p = _schedule(c, leg, arrive, plain, start, slots);
      if (p != null) out.add(p);
    }

    add(plain);

    // Part of rule 6: a restaurant that would arrive early may idle until its
    // meal slot starts (lunch 12:00, dinner 18:30), up to a cap, if it still
    // finishes in time. Cafes are flexible and never wait.
    if (place.type == PlaceType.restaurant) {
      final slotStart = _nextMealStart(plain);
      if (slotStart != null && slotStart - plain <= maxMealIdleMinutes) {
        if (_earliestStart(windows, place.avgVisitMin, slotStart) == slotStart) add(slotStart);
      }
    }
    return out;
  }

  /// [plain] is the earliest possible start, [start] the chosen one (later when
  /// the restaurant idles for its meal slot).
  _Placement? _schedule(int c, _Leg? leg, int arrive, int plain, int start, int slots) {
    final place = places[c];
    final leave = start + place.avgVisitMin;
    if (leave > dayEndMinute) return null; // rule 7
    if (leg != null && leg.taxi && leg.minutes > maxTaxiHopMinutes) return null; // too far for a day plan

    // Waiting for the doors to open costs 1 per minute; idling for a meal slot costs less.
    var cost = (leg?.minutes ?? 0) + (plain - arrive) + (start - plain) * mealWaitCostPerMinute;
    if (leg != null && leg.meters > longLegMeters) cost += longLegPenalty; // rule 8

    // Rule 5: heat, for outdoor places only.
    var heat = 0;
    if (place.outdoor) {
      final from = start > heatStartMinute ? start : heatStartMinute;
      final to = leave < heatEndMinute ? leave : heatEndMinute;
      heat = to > from ? to - from : 0;
      cost += heat * heatPenaltyPerMinute;
    }

    // Rule 6: a restaurant should start in a meal slot, and two restaurants
    // never share one. A restaurant belongs to the meal NEAREST its start (so
    // a snack at 14:40 still counts as lunch, not as a loophole).
    var nextSlots = slots;
    if (place.type == PlaceType.restaurant) {
      final meal = start <= mealSplitMinute ? 1 : 2;
      if (slots & meal != 0) return null;
      nextSlots |= meal;
      cost += _minutesOutsideMeals(start) * mealPenaltyPerMinute;
    }

    return _Placement(
      _Step(index: c, arrive: arrive, start: start, leave: leave, leg: leg, heatMinutes: heat),
      cost,
      nextSlots,
    );
  }

  /// The earliest start at or after [arrive] that lets the visit finish inside one window.
  static int? _earliestStart(List<OpenWindow> sortedWindows, int visit, int arrive) {
    for (final w in sortedWindows) {
      final s = arrive > w.open ? arrive : w.open;
      if (s + visit <= w.close) return s;
    }
    return null;
  }

  /// The start of the next meal slot after [start], or null if [start] is
  /// already inside a slot or past the last one.
  static int? _nextMealStart(int start) {
    if (start < lunchStartMinute) return lunchStartMinute;
    if (start > lunchEndMinute && start < dinnerStartMinute) return dinnerStartMinute;
    return null;
  }

  static int _minutesOutsideMeals(int start) {
    int away(int lo, int hi) => start < lo ? lo - start : start > hi ? start - hi : 0;
    final a = away(lunchStartMinute, lunchEndMinute);
    final b = away(dinnerStartMinute, dinnerEndMinute);
    return a < b ? a : b;
  }

  _Solution _toSolution(List<_Step> steps) {
    final stops = <ScheduledStop>[];
    for (final s in steps) {
      final notes = [
        if (s.leg != null && s.leg!.taxi) 'Taxi recommended (~${(s.leg!.meters / 1000).toStringAsFixed(1)} km)',
        if (s.heatMinutes > 0) heatNote,
      ];
      stops.add(ScheduledStop(
        place: places[s.index],
        arriveMin: s.arrive,
        startMin: s.start,
        leaveMin: s.leave,
        travelMinFromPrev: s.leg?.minutes ?? 0,
        taxi: s.leg?.taxi ?? false,
        note: notes.isEmpty ? null : notes.join(' · '),
        area: areas[s.index],
      ));
    }
    return _Solution(stops, {for (final s in stops) s.place.id});
  }
}
