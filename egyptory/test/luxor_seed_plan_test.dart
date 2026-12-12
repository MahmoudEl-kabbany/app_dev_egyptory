import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/services/location_service.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/planner/candidates.dart';
import 'package:egyptory/features/planner/gemini_planner_service.dart';
import 'package:egyptory/features/planner/planner_service.dart';
import 'package:egyptory/features/planner/route_optimizer.dart';
import 'package:egyptory/features/planner/taste_picker.dart';
import 'package:egyptory/features/planner/widgets/planner_tester_tile.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

/// Stands in for Gemini: answers with the code picker's choice.
class _CodeAsGemini extends TastePicker {
  @override
  Future<PickResult> pickWithSource(PickRequest request) async {
    final r = await CodeTastePicker().pickWithSource(request);
    return PickResult(r.ids, PickSource.gemini);
  }
}

Future<List<List<int>>> straight(List<LatLng> pts) async => [
  for (final a in pts)
    [for (final b in pts) a == b ? 0 : Geo.meters(a, b).round()],
];

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  late List<Place> places;
  late City luxor;

  setUpAll(() {
    // The seed script turns {lat, lng} into a GeoPoint; do the same here.
    GeoPoint geo(Object? v) => GeoPoint(
      ((v as Map)['lat'] as num).toDouble(),
      (v['lng'] as num).toDouble(),
    );
    places = [
      for (final m in (_json('seed/places_luxor.json')['places'] as List))
        Place.fromMap((m as Map)['id'] as String, {
          ...Map<String, dynamic>.from(m),
          'location': geo(m['location']),
        }),
    ];
    final c = (_json('seed/cities.json')['cities'] as List)
        .cast<Map<String, dynamic>>()
        .firstWhere((c) => c['id'] == 'luxor');
    luxor = City.fromMap('luxor', {
      'nameEn': c['nameEn'],
      'nameAr': c['nameAr'],
      'center': geo(c['center']),
    });
  });

  Future<GeminiPlannerService> service({
    required bool withCity,
    List<Restaurant> campaigns = const [],
    bool Function()? isPremium,
  }) async {
    final db = Db(FakeFirebaseFirestore());
    for (final p in places) {
      await db.places.doc(p.id).set(p);
    }
    if (withCity) await db.cities.doc('luxor').set(luxor);
    return GeminiPlannerService(
      places: PlacesRepository(db),
      picker: _CodeAsGemini(),
      matrix: straight,
      restaurants: (_) async => campaigns,
      isPremium: isPremium,
    );
  }

  PlanRequest request({bool noFeatured = false, bool isFamilyTrip = false}) {
    const tastes = ['ancient-history', 'street-food', 'nile'];
    return PlanRequest(
      trip: Trip(
        id: 't',
        cityId: 'luxor',
        title: 'Luxor',
        startDate: DateTime(2026, 1, 5), // a Monday
        organizerId: 'u',
        pace: Pace.medium,
        mergedTastes: tastes,
        noFeatured: noFeatured,
        isFamilyTrip: isFamilyTrip,
      ),
      dayIndex: 0,
      memberTastes: const [tastes],
    );
  }

  test('the Luxor seed has the places this test relies on', () {
    expect(places.length, greaterThanOrEqualTo(14));
    expect(
      places.map((p) => p.id),
      containsAll(['luxor-esna-temple', 'luxor-karnak', 'luxor-nile-terrace']),
    );
    expect(
      places.every((p) => p.ratingAvg > 0),
      isTrue,
      reason: 'every seeded place has a baseline rating',
    );
  });

  test('a normal Luxor day: Esna is not offered, the hops are short, and the day ends in time', () async {
    final debug = await (await service(withCity: true))
        .generateDetailed(request());

    // ignore: avoid_print
    print(
      '\n=== Luxor (ancient-history, street-food, nile; medium) ===\n${describePlan(debug)}\n'
      'Picked by the code picker, in priority order: ${debug.pickedIds}\n===',
    );

    expect(debug.source, PickSource.gemini);
    expect(debug.pickedIds, isNot(contains('luxor-esna-temple')));
    expect(debug.stops, isNotEmpty);
    expect(
      debug.scheduled.every((s) => s.travelMinFromPrev <= maxTaxiHopMinutes),
      isTrue,
    );
    expect(debug.scheduled.every((s) => s.leaveMin <= dayEndMinute), isTrue);
    expect(
      debug.scheduled.map((s) => s.place.id),
      isNot(contains('luxor-esna-temple')),
    );
    // The totals add up to what the stops say.
    expect(
      debug.totalTravelMin,
      debug.scheduled.fold<int>(0, (a, s) => a + s.travelMinFromPrev),
    );
    expect(
      debug.totalWaitMin,
      debug.scheduled.fold<int>(0, (a, s) => a + s.waitMin),
    );
    expect(debug.totalHotMin, greaterThanOrEqualTo(0));
    expect(
      debug.areaSwitches,
      lessThanOrEqualTo(1),
      reason: 'the day crosses the Nile at most once',
    );
  });

  test('without a city centre nothing is filtered by distance (Esna is offered); with it, Esna is not', () async {
    final day = DateTime(2026, 1, 5);
    const tastes = ['ancient-history', 'street-food', 'nile'];
    final all = buildCandidates(
      cityPlaces: places,
      mergedTastes: tastes,
      avoidPlaceIds: const [],
      day: day,
    );
    final near = buildCandidates(
      cityPlaces: places,
      mergedTastes: tastes,
      avoidPlaceIds: const [],
      day: day,
      cityCenter: LatLng(luxor.center.latitude, luxor.center.longitude),
    );
    expect(all.map((c) => c.place.id), contains('luxor-esna-temple'));
    expect(near.map((c) => c.place.id), isNot(contains('luxor-esna-temple')));
    expect(near.length, all.length - 1);
    // Even unfiltered, the optimizer will not send you on a taxi hop over 45 minutes.
    final debug = await (await service(withCity: false))
        .generateDetailed(request());
    expect(
      debug.scheduled.every((s) => s.travelMinFromPrev <= maxTaxiHopMinutes),
      isTrue,
    );
  });

  test(
    'ordinary Luxor plan can insert and label the active Nile Terrace campaign',
    () async {
      final serviceForPlan = await service(
        withCity: true,
        campaigns: [
          Restaurant(
            id: 'nile-terrace',
            ownerId: 'owner',
            placeId: 'luxor-nile-terrace',
            cityId: 'luxor',
            name: 'Nile Terrace',
            nameAr: 'نايل تراس',
            featuredUntil: DateTime.now().add(const Duration(days: 7)),
            featuredSlots: const [MealSlot.lunch, MealSlot.dinner],
            tags: const ['street-food', 'nile'],
          ),
        ],
      );

      final result = await serviceForPlan.generateDetailed(request());
      expect(result.featuredInserted, isTrue);
      expect(result.featuredId, 'luxor-nile-terrace');
      final stop = result.stops.singleWhere(
        (item) => item.placeId == 'luxor-nile-terrace',
      );
      expect(stop.isFeatured, isTrue);
      expect(stop.note, contains('Featured'));
    },
  );

  test('premium plan excludes the same active featured campaign', () async {
    final campaign = Restaurant(
      id: 'nile-terrace',
      ownerId: 'owner',
      placeId: 'luxor-nile-terrace',
      cityId: 'luxor',
      name: 'Nile Terrace',
      nameAr: 'نايل تراس',
      featuredUntil: DateTime.now().add(const Duration(days: 7)),
      featuredSlots: const [MealSlot.lunch, MealSlot.dinner],
    );
    final premiumUser = await service(
      withCity: true,
      campaigns: [campaign],
      isPremium: () => true,
    );
    final premiumTrip = await service(withCity: true, campaigns: [campaign]);

    final userResult = await premiumUser.generateDetailed(request());
    final tripResult = await premiumTrip.generateDetailed(
      request(noFeatured: true),
    );
    expect(
      userResult.stops.map((stop) => stop.placeId),
      isNot(contains('luxor-nile-terrace')),
    );
    expect(
      tripResult.stops.map((stop) => stop.placeId),
      isNot(contains('luxor-nile-terrace')),
    );
    expect(userResult.featuredInserted, isFalse);
    expect(tripResult.featuredInserted, isFalse);
  });
}
