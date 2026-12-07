import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/services/location_service.dart';
import 'package:egyptory/features/planner/route_optimizer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

/// 2026-01-05 is a Monday.
final monday = DateTime(2026, 1, 5);
final tuesday = DateTime(2026, 1, 6);

int hm(int h, [int m = 0]) => h * 60 + m;

/// A point [km] north of a fixed origin (1 km is about 0.009 degrees).
GeoPoint at(double km) => GeoPoint(25.0 + km * 0.009, 32.0);

/// The same hours every day.
OpeningHours daily(int open, int close) =>
    OpeningHours({for (final d in OpeningHours.days) d: [OpenWindow(open, close)]});

Place place(
  String id, {
  double km = 0,
  int visit = 60,
  PlaceType type = PlaceType.monument,
  bool outdoor = false,
  OpeningHours? hours,
}) =>
    Place(
      id: id,
      cityId: 'luxor',
      nameEn: id.toUpperCase(),
      nameAr: id,
      location: at(km),
      type: type,
      avgVisitMin: visit,
      outdoor: outdoor,
      hours: hours ?? daily(hm(6), hm(23)),
    );

/// Straight-line meters: no network.
Future<List<List<int>>> straight(List<LatLng> pts) async => [
      for (final a in pts) [for (final b in pts) a == b ? 0 : Geo.meters(a, b).round()],
    ];

RouteOptimizer optimizer([DistanceMatrix? matrix]) => RouteOptimizer(matrix: matrix ?? straight);

List<String> ids(OptimizedRoute r) => [for (final s in r.stops) s.place.id];

void main() {
  test('the test date is a Monday', () => expect(monday.weekday, DateTime.monday));

  group('basics', () {
    test('a single place starts at 09:00 and has no travel', () async {
      final r = await optimizer().optimize(places: [place('a', visit: 90)], day: monday, pace: Pace.medium);
      expect(ids(r), ['a']);
      final s = r.stops.single;
      expect(s.arriveMin, hm(9));
      expect(s.startMin, hm(9));
      expect(s.leaveMin, hm(10, 30));
      expect(s.travelMinFromPrev, 0);
      expect(s.taxi, isFalse);
      expect(s.note, isNull);
      expect(r.droppedPlaceIds, isEmpty);
    });

    test('no places gives an empty route', () async {
      final r = await optimizer().optimize(places: const [], day: monday, pace: Pace.medium);
      expect(r.stops, isEmpty);
      expect(r.droppedPlaceIds, isEmpty);
    });

    test('two places are ordered by distance, not by picker order', () async {
      // From the start point: A is 0.5 km away, B 1.0 km. The picker listed B first.
      final r = await optimizer().optimize(
        places: [place('b', km: 1.0), place('a', km: 0.5)],
        day: monday,
        pace: Pace.medium,
        startPoint: const LatLng(25.0, 32.0),
      );
      expect(ids(r), ['a', 'b']);
      expect(r.stops.first.travelMinFromPrev, greaterThan(0)); // the start point is the origin of leg 1
      expect(r.stops.every((s) => !s.taxi), isTrue);
    });

    test('a start point is the origin of the first leg but is not a stop', () async {
      final r = await optimizer().optimize(
        places: [place('a', km: 1.0)],
        day: monday,
        pace: Pace.medium,
        startPoint: const LatLng(25.0, 32.0),
      );
      expect(r.stops, hasLength(1));
      expect(r.stops.single.travelMinFromPrev, 13); // ~1 km, 12.05 min rounded up
      expect(r.stops.single.arriveMin, hm(9) + 13);
    });

    test('startMinute moves the whole day', () async {
      final r = await optimizer().optimize(places: [place('a')], day: monday, startMinute: hm(14), pace: Pace.medium);
      expect(r.stops.single.startMin, hm(14));
    });

    test('the same place twice is used once', () async {
      final r = await optimizer().optimize(places: [place('a'), place('a')], day: monday, pace: Pace.medium);
      expect(ids(r), ['a']);
      expect(r.droppedPlaceIds, isEmpty);
    });
  });

  group('opening hours', () {
    test('a place closed that weekday is dropped with a note', () async {
      final tueOnly = OpeningHours({
        'tue': [OpenWindow(hm(9), hm(17))],
      });
      final r = await optimizer().optimize(
        places: [place('a'), place('closed', hours: tueOnly)],
        day: monday,
        pace: Pace.medium,
      );
      expect(ids(r), ['a']);
      expect(r.droppedPlaceIds, ['closed']);
      expect(r.notes.single, contains('CLOSED'));
      expect(r.notes.single, contains('closed on Mondays'));

      final onTuesday = await optimizer().optimize(
        places: [place('closed', hours: tueOnly)],
        day: tuesday,
        pace: Pace.medium,
      );
      expect(ids(onTuesday), ['closed']);
    });

    test('a place never open long enough for its visit is dropped', () async {
      final r = await optimizer().optimize(
        places: [place('short', visit: 120, hours: daily(hm(10), hm(11)))],
        day: monday,
        pace: Pace.medium,
      );
      expect(r.stops, isEmpty);
      expect(r.droppedPlaceIds, ['short']);
      expect(r.notes.single, contains('long enough'));
    });

    test('arriving early waits until opening, and the wait is reported', () async {
      final r = await optimizer().optimize(
        places: [place('late', visit: 60, hours: daily(hm(10), hm(18)))],
        day: monday,
        pace: Pace.medium,
      );
      final s = r.stops.single;
      expect(s.arriveMin, hm(9));
      expect(s.startMin, hm(10));
      expect(s.waitMin, 60);
      expect(s.leaveMin, hm(11));
    });

    test('a visit must finish inside the window (half-open: finishing at close is fine)', () async {
      final fits = await optimizer().optimize(
        places: [place('x', visit: 60, hours: daily(hm(9), hm(10)))],
        day: monday,
        pace: Pace.medium,
      );
      expect(ids(fits), ['x']);
      final late = await optimizer().optimize(
        places: [place('x', visit: 60, hours: daily(hm(9), hm(10)))],
        day: monday,
        startMinute: hm(9, 1),
        pace: Pace.medium,
      );
      expect(late.droppedPlaceIds, ['x']);
    });

    test('a two-window place is used in its evening window when the morning one is gone', () async {
      final twoWindows = OpeningHours({
        for (final d in OpeningHours.days) d: [OpenWindow(hm(9), hm(14)), OpenWindow(hm(17), hm(21))],
      });
      // 13:00 start: a 90 minute visit cannot finish before the 14:00 close.
      final r = await optimizer().optimize(
        places: [
          place('filler', visit: 180, km: 0),
          place('museum', visit: 90, km: 0, hours: twoWindows),
        ],
        day: monday,
        startMinute: hm(13),
        pace: Pace.medium,
      );
      expect(ids(r), ['filler', 'museum']);
      final museum = r.stops.last;
      expect(museum.arriveMin, hm(16));
      expect(museum.startMin, hm(17));
      expect(museum.leaveMin, hm(18, 30));
    });

    test('a two-window place uses the morning window when it fits', () async {
      final twoWindows = OpeningHours({
        for (final d in OpeningHours.days) d: [OpenWindow(hm(9), hm(14)), OpenWindow(hm(17), hm(21))],
      });
      final r = await optimizer().optimize(
        places: [place('museum', visit: 90, hours: twoWindows)],
        day: monday,
        pace: Pace.medium,
      );
      expect(r.stops.single.startMin, hm(9));
    });
  });

  group('heat', () {
    test('an outdoor place is moved before 11:00', () async {
      final r = await optimizer().optimize(
        places: [place('indoor', visit: 120), place('outdoor', visit: 60, outdoor: true)],
        day: monday,
        pace: Pace.medium,
      );
      expect(ids(r), ['outdoor', 'indoor']);
      expect(r.stops.first.leaveMin, lessThanOrEqualTo(hm(11)));
      expect(r.stops.first.note, isNull);
    });

    test('an outdoor place is moved after 16:00', () async {
      // At 12:00 the indoor place takes 4 hours, so the outdoor one goes after it.
      final r = await optimizer().optimize(
        places: [place('indoor', visit: 240), place('outdoor', visit: 60, outdoor: true)],
        day: monday,
        startMinute: hm(12),
        pace: Pace.medium,
      );
      expect(ids(r), ['indoor', 'outdoor']);
      expect(r.stops.last.startMin, greaterThanOrEqualTo(hm(16)));
      expect(r.stops.last.note, isNull);
    });

    test('an unavoidable hot visit is scheduled anyway with a warning', () async {
      final r = await optimizer().optimize(
        places: [place('long', visit: 240, outdoor: true)],
        day: monday,
        pace: Pace.medium,
      );
      expect(ids(r), ['long']);
      expect(r.stops.single.note, 'Hot hours, bring water');
    });

    test('indoor places never get the heat warning', () async {
      final r = await optimizer().optimize(
        places: [place('museum', visit: 240)],
        day: monday,
        pace: Pace.medium,
      );
      expect(r.stops.single.note, isNull);
    });
  });

  group('meals', () {
    test('a lunch restaurant lands in 12:00-14:30', () async {
      final r = await optimizer().optimize(
        places: [
          place('a', visit: 150),
          place('b', visit: 60),
          place('lunch', visit: 40, type: PlaceType.restaurant),
        ],
        day: monday,
        pace: Pace.medium,
      );
      final lunch = r.stops.firstWhere((s) => s.place.id == 'lunch');
      expect(lunch.startMin, inInclusiveRange(hm(12), hm(14, 30)));
      expect(r.stops.last.place.id, 'lunch');
    });

    test('a cafe is flexible', () async {
      final r = await optimizer().optimize(
        places: [place('cafe', visit: 30, type: PlaceType.cafe), place('a', visit: 60)],
        day: monday,
        pace: Pace.medium,
      );
      expect(ids(r), ['cafe', 'a']); // picker order wins the tie; no meal penalty
    });

    test('two restaurants never share a meal slot', () async {
      // Both can only start at lunch time, so the lower priority one is dropped.
      final r = await optimizer().optimize(
        places: [
          place('r1', visit: 40, type: PlaceType.restaurant),
          place('r2', visit: 40, type: PlaceType.restaurant),
        ],
        day: monday,
        startMinute: hm(12),
        pace: Pace.medium,
      );
      expect(ids(r), ['r1']);
      expect(r.droppedPlaceIds, ['r2']);
    });

    test('with a sight in between, no two restaurants start in the same slot', () async {
      final r = await optimizer().optimize(
        places: [
          place('r1', visit: 40, type: PlaceType.restaurant),
          place('r2', visit: 40, type: PlaceType.restaurant),
          place('sight', visit: 150),
        ],
        day: monday,
        pace: Pace.medium,
      );
      int slot(ScheduledStop s) => s.startMin >= hm(12) && s.startMin <= hm(14, 30)
          ? 1
          : s.startMin >= hm(18, 30) && s.startMin <= hm(21)
              ? 2
              : 0;
      final slots = [for (final s in r.stops) if (s.place.type == PlaceType.restaurant && slot(s) != 0) slot(s)];
      expect(slots.toSet().length, slots.length);
    });

    test('a clash drops the restaurant that clashes, not an innocent stop', () async {
      final r = await optimizer().optimize(
        places: [
          place('r1', visit: 40, type: PlaceType.restaurant),
          place('r2', visit: 40, type: PlaceType.restaurant),
          place('sight', visit: 30),
        ],
        day: monday,
        startMinute: hm(12),
        pace: Pace.medium,
      );
      // Everything starts at 12:00, so both restaurants would land at lunch.
      // Dropping the last place (sight) would not help, so r2 goes instead.
      expect(r.droppedPlaceIds, ['r2']);
      expect(ids(r), containsAll(['r1', 'sight']));
    });
  });

  group('meal waiting', () {
    test('a restaurant after a morning sight waits until 12:00', () async {
      final r = await optimizer().optimize(
        places: [
          place('sight', visit: 90),
          place('lunch', visit: 40, type: PlaceType.restaurant),
        ],
        day: monday,
        pace: Pace.medium,
      );
      expect(ids(r), ['sight', 'lunch']);
      final lunch = r.stops.last;
      expect(lunch.arriveMin, hm(10, 30));
      expect(lunch.startMin, hm(12));
      expect(lunch.leaveMin, hm(12, 40));
    });

    test('the idle gap shows in waitMin', () async {
      final r = await optimizer().optimize(
        places: [
          place('sight', visit: 90),
          place('lunch', visit: 40, type: PlaceType.restaurant),
        ],
        day: monday,
        pace: Pace.medium,
      );
      expect(r.stops.first.waitMin, 0);
      expect(r.stops.last.waitMin, 90);
    });

    test('a cafe does not wait for a meal slot', () async {
      final r = await optimizer().optimize(
        places: [
          place('sight', visit: 90),
          place('cafe', visit: 30, type: PlaceType.cafe),
        ],
        day: monday,
        pace: Pace.medium,
      );
      expect(r.stops.every((s) => s.waitMin == 0), isTrue);
    });

    test('a restaurant does not idle for more than 2 hours', () async {
      // Arriving at 09:00 would mean 180 minutes of idling, so it starts at 09:00 instead.
      final r = await optimizer().optimize(
        places: [place('lunch', visit: 40, type: PlaceType.restaurant)],
        day: monday,
        pace: Pace.medium,
      );
      expect(r.stops.single.startMin, hm(9));
      expect(r.stops.single.waitMin, 0);
    });

    test('a second restaurant waits until 18:30 and the day still ends by 21:30', () async {
      final r = await optimizer().optimize(
        places: [
          place('a', visit: 150),
          place('b', visit: 150),
          place('c', visit: 90),
          place('r1', visit: 40, type: PlaceType.restaurant),
          place('r2', visit: 40, type: PlaceType.restaurant),
        ],
        day: monday,
        pace: Pace.medium,
      );
      expect(r.droppedPlaceIds, isEmpty);
      final meals = [for (final s in r.stops) if (s.place.type == PlaceType.restaurant) s]
        ..sort((x, y) => x.startMin.compareTo(y.startMin));
      expect(meals, hasLength(2));
      expect(meals.first.startMin, hm(12));
      expect(meals.last.startMin, hm(18, 30));
      expect(meals.last.waitMin, greaterThan(0));
      expect(meals.last.waitMin, lessThanOrEqualTo(120));
      expect(r.stops.every((s) => s.leaveMin <= hm(21, 30)), isTrue);
    });

    test('no restaurant waits if that would pass 21:30', () async {
      // Waiting for 18:30 would end at 21:50, so it starts straight away at 17:00.
      final r = await optimizer().optimize(
        places: [place('long dinner', visit: 200, type: PlaceType.restaurant)],
        day: monday,
        startMinute: hm(17),
        pace: Pace.medium,
      );
      final s = r.stops.single;
      expect(s.startMin, hm(17));
      expect(s.waitMin, 0);
      expect(s.leaveMin, lessThanOrEqualTo(hm(21, 30)));
    });

    test('a restaurant that can only wait past 21:30 is dropped, not squeezed in', () async {
      final r = await optimizer().optimize(
        places: [place('late', visit: 200, type: PlaceType.restaurant)],
        day: monday,
        startMinute: hm(18, 45),
        pace: Pace.medium,
      );
      expect(r.stops, isEmpty);
      expect(r.droppedPlaceIds, ['late']);
    });
  });

  group('pace and day end', () {
    List<Place> six() => [for (var i = 1; i <= 6; i++) place('p$i', visit: 30)];

    test('the pace caps the stops and drops the lowest priority', () async {
      final slow = await optimizer().optimize(places: six(), day: monday, pace: Pace.slow);
      expect(slow.stops, hasLength(4));
      expect(slow.droppedPlaceIds, ['p5', 'p6']);
      expect(ids(slow), isNot(contains('p5')));

      final medium = await optimizer().optimize(places: six(), day: monday, pace: Pace.medium);
      expect(medium.droppedPlaceIds, ['p6']);

      final fast = await optimizer().optimize(places: six(), day: monday, pace: Pace.fast);
      expect(fast.stops, hasLength(6));
      expect(fast.droppedPlaceIds, isEmpty);
    });

    test('closed places do not use up the pace cap', () async {
      final closed = OpeningHours({
        'tue': [OpenWindow(hm(9), hm(17))],
      });
      final r = await optimizer().optimize(
        places: [place('x', hours: closed), for (var i = 1; i <= 4; i++) place('p$i')],
        day: monday,
        pace: Pace.slow,
      );
      expect(r.stops, hasLength(4));
      expect(r.droppedPlaceIds, ['x']);
    });

    test('a day that overflows 21:30 drops the last place', () async {
      final r = await optimizer().optimize(
        places: [place('p1', visit: 120), place('p2', visit: 120), place('p3', visit: 120)],
        day: monday,
        startMinute: hm(17),
        pace: Pace.medium,
      );
      expect(ids(r), ['p1', 'p2']);
      expect(r.droppedPlaceIds, ['p3']);
      expect(r.stops.every((s) => s.leaveMin <= hm(21, 30)), isTrue);
      expect(r.stops.last.leaveMin, hm(21)); // finishing at exactly 21:30 would also be allowed
    });

    test('finishing exactly at 21:30 is allowed', () async {
      final r = await optimizer().optimize(
        places: [place('p', visit: 90)],
        day: monday,
        startMinute: hm(20),
        pace: Pace.medium,
      );
      expect(r.stops.single.leaveMin, hm(21, 30));
    });

    test('a start after the day end uses nothing', () async {
      final r = await optimizer().optimize(
        places: [place('p', visit: 30)],
        day: monday,
        startMinute: hm(22),
        pace: Pace.medium,
      );
      expect(r.stops, isEmpty);
      expect(r.droppedPlaceIds, ['p']);
    });
  });

  group('legs', () {
    test('a long leg is a taxi, with its note and taxi minutes', () async {
      final r = await optimizer().optimize(
        places: [place('a', km: 0), place('b', km: 5)],
        day: monday,
        pace: Pace.medium,
      );
      expect(ids(r), ['a', 'b']);
      final b = r.stops.last;
      expect(b.taxi, isTrue);
      expect(b.travelMinFromPrev, 5 + 10); // 5 + ceil(5000 / 500)
      expect(b.note, 'Taxi recommended (~5.0 km)');
      expect(r.stops.first.taxi, isFalse);
    });

    test('20 minutes on foot is still a walk, 21 is a taxi', () async {
      Future<List<List<int>>> fixed(int meters) async => [
            [0, meters],
            [meters, 0],
          ];
      final walk = await optimizer((_) => fixed(1660)).optimize(
        places: [place('a'), place('b')],
        day: monday,
        pace: Pace.medium,
      );
      expect(walk.stops.last.taxi, isFalse);
      expect(walk.stops.last.travelMinFromPrev, 20);

      final taxi = await optimizer((_) => fixed(1661)).optimize(
        places: [place('a'), place('b')],
        day: monday,
        pace: Pace.medium,
      );
      expect(taxi.stops.last.taxi, isTrue);
      expect(taxi.stops.last.travelMinFromPrev, 5 + 4); // ceil(1661 / 500)
      expect(taxi.stops.last.note, 'Taxi recommended (~1.7 km)');
    });

    test('a zig-zag across the river is avoided: stops on each side are grouped', () async {
      // East bank at 0 km, west bank at 6 km. Picker order alternates.
      final r = await optimizer().optimize(
        places: [place('e1', km: 0), place('w1', km: 6), place('e2', km: 0.2), place('w2', km: 6.2)],
        day: monday,
        pace: Pace.medium,
      );
      final sides = [for (final s in r.stops) s.place.id.startsWith('e') ? 'e' : 'w'];
      var switches = 0;
      for (var i = 1; i < sides.length; i++) {
        if (sides[i] != sides[i - 1]) switches++;
      }
      expect(switches, 1);
    });

    test('an unreachable pair is never chosen when another order avoids it', () async {
      // a and b (picker positions 0 and 2) cannot be connected; going through c is fine.
      int d(int i, int j) => i == j ? 0 : ((i - j).abs() == 2 ? 9999 * 83 : 300);
      final r = await optimizer((pts) async => [
            for (var i = 0; i < pts.length; i++) [for (var j = 0; j < pts.length; j++) d(i, j)],
          ]).optimize(
        places: [place('a'), place('c'), place('b')],
        day: monday,
        pace: Pace.medium,
      );
      expect(r.stops, hasLength(3));
      expect(r.stops.every((s) => s.travelMinFromPrev < 100), isTrue);
    });
  });

  group('robustness', () {
    test('a matrix that throws still returns a route (straight-line fallback)', () async {
      final r = await optimizer((_) async => throw Exception('network down')).optimize(
        places: [place('a', km: 0), place('b', km: 0.5)],
        day: monday,
        pace: Pace.medium,
      );
      expect(ids(r), ['a', 'b']);
      expect(r.stops.last.travelMinFromPrev, greaterThan(0));
    });

    test('a matrix that throws synchronously still returns a route', () async {
      final r = await optimizer((_) => throw StateError('boom')).optimize(
        places: [place('a'), place('b')],
        day: monday,
        pace: Pace.medium,
      );
      expect(r.stops, hasLength(2));
    });

    test('a malformed matrix is replaced by straight-line meters', () async {
      final r = await optimizer((_) async => [
            [0],
          ]).optimize(
        places: [place('a'), place('b', km: 0.5)],
        day: monday,
        pace: Pace.medium,
      );
      expect(r.stops, hasLength(2));
    });

    test('identical input gives identical output', () async {
      final input = [
        place('a', km: 0, visit: 90, outdoor: true),
        place('b', km: 1.2, visit: 60),
        place('c', km: 0.4, visit: 45, type: PlaceType.restaurant),
        place('d', km: 3.0, visit: 120),
        place('twin1', km: 0.4, visit: 30),
        place('twin2', km: 0.4, visit: 30),
      ];
      String fingerprint(OptimizedRoute r) => [
            for (final s in r.stops) '${s.place.id}@${s.arriveMin}-${s.startMin}-${s.leaveMin}/${s.travelMinFromPrev}/${s.taxi}/${s.note}',
            'dropped:${r.droppedPlaceIds}',
          ].join('|');
      final first = await optimizer().optimize(places: input, day: monday, pace: Pace.fast);
      final second = await optimizer().optimize(places: input, day: monday, pace: Pace.fast);
      final third = await RouteOptimizer(matrix: straight).optimize(places: input, day: monday, pace: Pace.fast);
      expect(fingerprint(second), fingerprint(first));
      expect(fingerprint(third), fingerprint(first));
    });

    test('equal-score orders keep the picker order', () async {
      final r = await optimizer().optimize(
        places: [place('x', km: 0), place('y', km: 0), place('z', km: 0)],
        day: monday,
        pace: Pace.medium,
      );
      expect(ids(r), ['x', 'y', 'z']);
    });
  });

  group('taxi hop cap', () {
    test('the cap is 45 minutes and the note is "Too far for a day plan"', () {
      expect(maxTaxiHopMinutes, 45);
      expect(tooFarNote, 'Too far for a day plan');
    });

    // Matrix with exact meters between named points, in the order asked for.
    DistanceMatrix fixed(Map<String, int> pairs, List<String> names) => (pts) async => [
          for (var i = 0; i < pts.length; i++)
            [for (var j = 0; j < pts.length; j++) i == j ? 0 : pairs['${names[i]}-${names[j]}'] ?? pairs['${names[j]}-${names[i]}']!],
        ];

    test('a hop of exactly 45 minutes (20 km) is still allowed', () async {
      // 5 + ceil(20000 / 500) = 45
      final r = await optimizer(fixed({'a-b': 20000}, ['a', 'b'])).optimize(
        places: [place('a', visit: 30), place('b', visit: 30)],
        day: monday,
        pace: Pace.medium,
      );
      expect(ids(r), hasLength(2));
      expect(r.stops.last.travelMinFromPrev, 45);
      expect(r.droppedPlaceIds, isEmpty);
    });

    test('a hop of 46 minutes makes every order infeasible, so the farthest place is dropped', () async {
      final r = await optimizer(fixed({'a-b': 20001}, ['a', 'b'])).optimize(
        places: [place('a', visit: 30), place('b', visit: 30)],
        day: monday,
        pace: Pace.medium,
      );
      expect(r.stops, hasLength(1));
      expect(r.droppedPlaceIds, hasLength(1));
      expect(r.notes.single, contains('Too far for a day plan'));
    });

    test('every order has a long hop: the farthest place goes, whatever its priority', () async {
      // The picker's first choice is 30 km out; the other two are together.
      final r = await optimizer().optimize(
        places: [place('far', km: 30, visit: 30), place('a', km: 0, visit: 30), place('b', km: 0.5, visit: 30)],
        day: monday,
        pace: Pace.medium,
      );
      expect(ids(r), ['a', 'b']);
      expect(r.droppedPlaceIds, ['far']);
      expect(r.notes.single, 'FAR: Too far for a day plan');
      expect(r.stops.every((s) => s.travelMinFromPrev <= maxTaxiHopMinutes), isTrue);
    });

    test('an order with a long hop is skipped when another order avoids it', () async {
      // a - c - b along a line: a-b is 30 km (65 min), but a-c and c-b are 15 km (35 min).
      final r = await optimizer().optimize(
        places: [place('a', km: 0, visit: 30), place('b', km: 30, visit: 30), place('c', km: 15, visit: 30)],
        day: monday,
        pace: Pace.medium,
      );
      expect(r.droppedPlaceIds, isEmpty);
      expect(ids(r).toSet(), {'a', 'b', 'c'});
      expect(ids(r)[1], 'c'); // c is in the middle: neither end hops 30 km
      expect(r.stops.every((s) => s.travelMinFromPrev <= maxTaxiHopMinutes), isTrue);
    });

    test('a place too far from the start point is dropped', () async {
      final r = await optimizer().optimize(
        places: [place('near', km: 1, visit: 30), place('esna', km: 55, visit: 30)],
        day: monday,
        pace: Pace.medium,
        startPoint: const LatLng(25.0, 32.0),
      );
      expect(ids(r), ['near']);
      expect(r.droppedPlaceIds, ['esna']);
      expect(r.notes.single, contains('Too far for a day plan'));
    });

    test('a single place too far from the start point leaves an empty day', () async {
      final r = await optimizer().optimize(
        places: [place('esna', km: 55, visit: 30)],
        day: monday,
        pace: Pace.medium,
        startPoint: const LatLng(25.0, 32.0),
      );
      expect(r.stops, isEmpty);
      expect(r.droppedPlaceIds, ['esna']);
    });

    test('a single place with no start point has no hop, so it stays', () async {
      final r = await optimizer().optimize(places: [place('esna', km: 55, visit: 30)], day: monday, pace: Pace.medium);
      expect(ids(r), ['esna']);
    });

    test('short taxi hops are unaffected', () async {
      final r = await optimizer().optimize(
        places: [place('a', km: 0, visit: 30), place('b', km: 18, visit: 30)],
        day: monday,
        pace: Pace.medium,
      );
      expect(ids(r), hasLength(2));
      expect(r.stops.last.taxi, isTrue);
    });
  });

  group('areas', () {
    List<int> areasOf(List<Place> ps) => assignAreas(ps);

    test('the link distance is 3.5 km and the extra-switch penalty is 500', () {
      expect(areaLinkMeters, 3500);
      expect(areaSwitchPenalty, 500);
    });

    test('3.4 km apart is one area, 3.6 km apart is two', () {
      expect(areasOf([place('a', km: 0), place('b', km: 3.4)]), [0, 0]);
      expect(areasOf([place('a', km: 0), place('b', km: 3.6)]), [0, 1]);
    });

    test('single linkage: a chain of places within 3.5 km is one area, however long', () {
      // 3 km steps: the ends are 9 km apart but linked through the middle places.
      expect(areasOf([place('a', km: 0), place('b', km: 3), place('c', km: 6), place('d', km: 9)]), [0, 0, 0, 0]);
    });

    test('areas are numbered from 0 in the order the places were given', () {
      expect(areasOf([place('x', km: 10), place('y', km: 0), place('z', km: 10.5), place('w', km: 0.5)]), [0, 1, 0, 1]);
    });

    test('stops carry their area, and the switches are counted between consecutive stops', () async {
      final r = await optimizer().optimize(
        places: [place('a', km: 0, visit: 30), place('b', km: 0.5, visit: 30), place('c', km: 10, visit: 30), place('d', km: 10.5, visit: 30)],
        day: monday,
        pace: Pace.medium,
      );
      expect(r.stops, hasLength(4));
      expect({for (final s in r.stops) s.area}, {0, 1});
      expect(countAreaSwitches(r.stops), 1);
    });

    test('a single area: no switches, and the nearest-first order is unchanged', () async {
      final r = await optimizer().optimize(
        places: [place('c', km: 1.5), place('a', km: 0.0), place('b', km: 0.7)],
        day: monday,
        pace: Pace.medium,
        startPoint: const LatLng(25.0, 32.0),
      );
      expect(ids(r), ['a', 'b', 'c']);
      expect(r.stops.every((s) => s.area == 0), isTrue);
      expect(countAreaSwitches(r.stops), 0);
    });

    // Two clusters 10 km apart. West has an outdoor visit that wants to dodge the
    // midday heat and a place that closes early; East has indoor places.
    List<Place> twoClusters({bool earlyCloserWest = true}) => [
          place('w1', km: 0, visit: 90, outdoor: true, hours: daily(hm(6), earlyCloserWest ? hm(11, 30) : hm(23))),
          place('w2', km: 0.5, visit: 90, outdoor: true),
          place('w3', km: 1.0, visit: 60),
          place('e1', km: 10, visit: 90, outdoor: true),
          place('e2', km: 10.5, visit: 60, hours: daily(hm(12), hm(22))),
          place('e3', km: 11, visit: 60),
        ];

    test('two clusters with an early closer and heat pressure never produce more than one switch', () async {
      for (final early in [true, false]) {
        final places = twoClusters(earlyCloserWest: early);
        for (final pace in [Pace.medium, Pace.fast]) {
          final r = await optimizer().optimize(places: places, day: monday, pace: pace);
          expect(r.stops.length, greaterThanOrEqualTo(5), reason: 'early=$early $pace');
          expect(countAreaSwitches(r.stops), lessThanOrEqualTo(1), reason: 'early=$early $pace: ${ids(r)}');
        }
      }
    });

    test('a different picker order does not bring the crossings back', () async {
      final places = twoClusters();
      for (final order in [places, places.reversed.toList(), [places[3], places[0], places[4], places[1], places[5], places[2]]]) {
        final r = await optimizer().optimize(places: order, day: monday, pace: Pace.fast);
        expect(countAreaSwitches(r.stops), lessThanOrEqualTo(1), reason: '${ids(r)}');
      }
    });

    test('when a one-switch order is impossible the extra switch is still allowed', () async {
      // w1 is only open 09:00-10:00 and e1 only 12:00-13:00 (cannot be reached any other way),
      // and w2 only 14:00-15:00: West, East, West is the only feasible order.
      final r = await optimizer().optimize(
        places: [
          place('w1', km: 0, visit: 60, hours: daily(hm(9), hm(10))),
          place('e1', km: 10, visit: 60, hours: daily(hm(12), hm(13))),
          place('w2', km: 0.5, visit: 60, hours: daily(hm(14), hm(15))),
        ],
        day: monday,
        pace: Pace.medium,
      );
      expect(ids(r), ['w1', 'e1', 'w2']);
      expect(countAreaSwitches(r.stops), 2);
      expect(r.droppedPlaceIds, isEmpty);
    });

    test('the same input always gives the same plan', () async {
      final places = twoClusters();
      final first = await optimizer().optimize(places: places, day: monday, pace: Pace.fast);
      final second = await optimizer().optimize(places: places, day: monday, pace: Pace.fast);
      expect(ids(second), ids(first));
      expect([for (final s in second.stops) s.startMin], [for (final s in first.stops) s.startMin]);
      expect([for (final s in second.stops) s.area], [for (final s in first.stops) s.area]);
    });
  });
}
