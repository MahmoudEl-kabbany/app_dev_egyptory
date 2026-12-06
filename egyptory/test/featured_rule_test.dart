import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/services/location_service.dart';
import 'package:egyptory/features/planner/featured_rule.dart';
import 'package:egyptory/features/planner/route_optimizer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

final monday = DateTime(2026, 1, 5); // a Monday

int hm(int h, [int m = 0]) => h * 60 + m;

GeoPoint at(double km) => GeoPoint(25.0 + km * 0.009, 32.0);

OpeningHours daily(int open, int close) =>
    OpeningHours({for (final d in OpeningHours.days) d: [OpenWindow(open, close)]});

Place sight(String id, {double km = 0, int visit = 60}) => Place(
      id: id,
      cityId: 'luxor',
      nameEn: id,
      nameAr: id,
      location: at(km),
      avgVisitMin: visit,
      hours: daily(hm(6), hm(23)),
    );

Place restaurant(
  String id, {
  double km = 0,
  int visit = 60,
  bool featured = true,
  List<String> tags = const ['street-food'],
}) =>
    Place(
      id: id,
      cityId: 'luxor',
      nameEn: id,
      nameAr: id,
      location: at(km),
      type: PlaceType.restaurant,
      featured: featured,
      tags: tags,
      avgVisitMin: visit,
      hours: daily(hm(8), hm(23)),
    );

Future<List<List<int>>> straight(List<LatLng> pts) async => [
      for (final a in pts) [for (final b in pts) a == b ? 0 : Geo.meters(a, b).round()],
    ];

final optimizer = RouteOptimizer(matrix: straight);

Future<OptimizedRoute> plan(List<Place> picked, {int start = 540}) =>
    optimizer.optimize(places: picked, day: monday, startMinute: start, pace: Pace.medium);

Future<FeaturedOutcome> apply(
  OptimizedRoute route,
  List<Place> picked,
  List<Place> featured, {
  List<String> tastes = const ['street-food'],
  bool noFeatured = false,
  bool isPremium = false,
  int start = 540,
  Map<String, List<MealSlot>> slots = const {},
}) =>
    applyFeaturedRule(
      optimizer: optimizer,
      route: route,
      picked: picked,
      featuredRestaurants: featured,
      mergedTastes: tastes,
      noFeatured: noFeatured,
      isPremium: isPremium,
      day: monday,
      pace: Pace.medium,
      startMinute: start,
      featuredSlots: slots,
    );

List<String> ids(OptimizedRoute r) => [for (final s in r.stops) s.place.id];

void main() {
  late List<Place> picked;
  late OptimizedRoute route;

  setUp(() async {
    // A long morning sight, then a short one: lunch fits naturally in between.
    picked = [sight('a', visit: 150), sight('b', km: 0.5, visit: 60)];
    route = await plan(picked);
  });

  group('inserted', () {
    test('a featured restaurant is added when it fits, labelled "Featured"', () async {
      final out = await apply(route, picked, [restaurant('nile-terrace', km: 0.3)]);
      expect(out.wasInserted, isTrue);
      expect(out.inserted!.id, 'nile-terrace');
      expect(ids(out.route), contains('nile-terrace'));
      expect(out.route.stops, hasLength(3));
      final stop = out.route.stops.firstWhere((s) => s.place.id == 'nile-terrace');
      expect(stop.note, 'Featured');
      expect(stop.startMin, inInclusiveRange(hm(12), hm(14, 30)));
      expect(out.route.droppedPlaceIds, isEmpty);
      expect(out.route.stops.every((s) => s.leaveMin <= hm(21, 30)), isTrue);
    });

    test('the label keeps any other note on that stop', () async {
      // The restaurant is 6 km away, so reaching it is a taxi leg.
      final out = await apply(route, picked, [restaurant('far', km: 6)]);
      if (out.wasInserted) {
        final stop = out.route.stops.firstWhere((s) => s.place.id == 'far');
        expect(stop.note, startsWith('Featured'));
        if (stop.taxi) expect(stop.note, contains('Taxi recommended'));
      }
    });

    test('other stops are untouched, only the new restaurant has the label', () async {
      final out = await apply(route, picked, [restaurant('nile-terrace', km: 0.3)]);
      expect([for (final s in out.route.stops) if (s.note == 'Featured') s.place.id], ['nile-terrace']);
    });

    test('a group that picked no tastes accepts a featured restaurant', () async {
      final out = await apply(route, picked, [restaurant('r', km: 0.3, tags: const ['lunch'])], tastes: const []);
      expect(out.wasInserted, isTrue);
    });

    test('a featured place that is not a restaurant is never inserted by the rule', () async {
      final out = await apply(route, picked, [sight('s').copyFeatured()]);
      expect(out.wasInserted, isFalse);
    });

    test('a restaurant already on the route is not added twice', () async {
      final r = restaurant('r', km: 0.3);
      final withIt = [...picked, r];
      final base = await plan(withIt);
      final out = await apply(base, withIt, [r]);
      expect(out.wasInserted, isFalse);
      expect(ids(out.route).where((i) => i == 'r'), hasLength(1));
    });
  });

  group('not inserted', () {
    test('when the trip is premium (noFeatured)', () async {
      final out = await apply(route, picked, [restaurant('r', km: 0.3)], noFeatured: true);
      expect(out.wasInserted, isFalse);
      expect(ids(out.route), ids(route));
    });

    test('when the user is premium', () async {
      final out = await apply(route, picked, [restaurant('r', km: 0.3)], isPremium: true);
      expect(out.wasInserted, isFalse);
      expect(ids(out.route), ids(route));
    });

    test('when there is no featured restaurant', () async {
      final out = await apply(route, picked, const []);
      expect(out.wasInserted, isFalse);
    });

    test('a restaurant that is not featured is ignored', () async {
      final out = await apply(route, picked, [restaurant('r', featured: false)]);
      expect(out.wasInserted, isFalse);
    });

    test('when it does not match any taste of the group', () async {
      final out = await apply(route, picked, [restaurant('r', km: 0.3, tags: const ['lunch'])], tastes: const ['temples']);
      expect(out.wasInserted, isFalse);
    });

    test('when the day is empty', () async {
      final out = await apply(const OptimizedRoute(), const [], [restaurant('r')]);
      expect(out.wasInserted, isFalse);
    });

    test('discarded when it cannot fit without dropping a stop', () async {
      // 17:00-22:00 is full: three sights and a 60 minute dinner do not fit before 21:30.
      final tight = [sight('p1', visit: 90), sight('p2', visit: 90), sight('p3', visit: 60)];
      final base = await plan(tight, start: hm(17));
      expect(ids(base), ['p1', 'p2', 'p3']);
      final out = await apply(base, tight, [restaurant('r', km: 0.1)], start: hm(17));
      expect(out.wasInserted, isFalse);
      expect(ids(out.route), ['p1', 'p2', 'p3']);
      expect(out.route.droppedPlaceIds, isEmpty);
    });

    test('discarded when it would finish after 21:30', () async {
      final one = [sight('s', visit: 60)];
      final base = await plan(one, start: hm(19));
      final out = await apply(base, one, [restaurant('long', visit: 150)], start: hm(19));
      expect(out.wasInserted, isFalse);
      expect(ids(out.route), ['s']);
      expect(out.route.stops.single.leaveMin, hm(20));
    });

    test('may bring a full day to the pace cap + 1, and no further', () async {
      final five = [for (var i = 1; i <= 5; i++) sight('p$i', km: i * 0.1, visit: 30)];
      final base = await plan(five);
      expect(base.stops, hasLength(5)); // medium pace: 5 stops
      final out = await apply(base, five, [restaurant('r', km: 0.2)]);
      expect(out.wasInserted, isTrue);
      expect(out.route.stops, hasLength(6)); // cap + 1
      expect(out.route.droppedPlaceIds, isEmpty);
    });

    test('the original route is returned unchanged, not rebuilt', () async {
      final out = await apply(route, picked, [restaurant('r', km: 0.3)], noFeatured: true);
      expect(identical(out.route, route), isTrue);
    });

    test('it never throws', () async {
      final broken = RouteOptimizer(matrix: (_) => throw StateError('no network'));
      final out = await applyFeaturedRule(
        optimizer: broken,
        route: route,
        picked: picked,
        featuredRestaurants: [restaurant('r', km: 0.3)],
        mergedTastes: const ['street-food'],
        noFeatured: false,
        isPremium: false,
        day: monday,
        pace: Pace.medium,
      );
      expect(ids(out.route).toSet(), containsAll(['a', 'b']));
    });
  });

  group('slots', () {
    test('featured for lunch only: accepted when it lands at lunch', () async {
      final out = await apply(route, picked, [restaurant('r', km: 0.3)], slots: {
        'r': [MealSlot.lunch],
      });
      expect(out.wasInserted, isTrue);
    });

    test('featured for dinner only: rejected when it would land at lunch', () async {
      final out = await apply(route, picked, [restaurant('r', km: 0.3)], slots: {
        'r': [MealSlot.dinner],
      });
      expect(out.wasInserted, isFalse);
    });

    test('featured for breakfast only: never inserted', () async {
      final out = await apply(route, picked, [restaurant('r', km: 0.3)], slots: {
        'r': [MealSlot.breakfast],
      });
      expect(out.wasInserted, isFalse);
    });

    test('no slots listed means lunch and dinner', () async {
      final out = await apply(route, picked, [restaurant('r', km: 0.3)], slots: {'r': const []});
      expect(out.wasInserted, isTrue);
    });
  });

  group('choosing the best restaurant', () {
    test('highest taste score wins, then the nearest to the middle of the route, then id', () async {
      final far = restaurant('f1', km: 5, tags: const ['street-food', 'nile']);
      final near = restaurant('f3', km: 0.25, tags: const ['street-food', 'nile']);
      final twin = restaurant('f4', km: 0.25, tags: const ['street-food', 'nile']);
      final weak = restaurant('f0', km: 0.25, tags: const ['street-food']);
      final tastes = ['street-food', 'nile'];

      final first = await apply(route, picked, [far, weak, twin, near], tastes: tastes);
      expect(first.inserted!.id, 'f3'); // 2 matches, nearest, lowest id of the twins

      final shuffled = await apply(route, picked, [near, twin, weak, far], tastes: tastes);
      expect(shuffled.inserted!.id, 'f3');

      final again = await apply(route, picked, [twin, far, near, weak], tastes: tastes);
      expect(again.inserted!.id, 'f3');
    });

    test('with equal taste, the nearer one wins even if its id sorts later', () async {
      final nearZ = restaurant('z', km: 0.25);
      final farA = restaurant('a-far', km: 3);
      final out = await apply(route, picked, [farA, nearZ]);
      expect(out.inserted!.id, 'z');
    });

    test('only the best is tried: if it does not fit, the route is left alone', () async {
      // The best one (2 matches) is featured for dinner only and would land at lunch.
      final best = restaurant('best', km: 0.25, tags: const ['street-food', 'nile']);
      final other = restaurant('other', km: 0.25);
      final out = await apply(route, picked, [best, other], tastes: const ['street-food', 'nile'], slots: {
        'best': [MealSlot.dinner],
      });
      expect(out.wasInserted, isFalse);
    });
  });
}

extension on Place {
  /// The same place, marked featured.
  Place copyFeatured() => Place(
        id: id,
        cityId: cityId,
        nameEn: nameEn,
        nameAr: nameAr,
        location: location,
        featured: true,
        hours: hours,
        avgVisitMin: avgVisitMin,
        tags: const ['street-food'],
      );
}
