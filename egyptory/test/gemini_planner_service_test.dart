import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/services/gemini_client.dart';
import 'package:egyptory/core/services/location_service.dart';
import 'package:egyptory/core/services/osrm_service.dart';
import 'package:egyptory/core/state/session_state.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/explore/explore_providers.dart';
import 'package:egyptory/features/planner/gemini_planner_service.dart';
import 'package:egyptory/features/planner/matrix_cache.dart';
import 'package:egyptory/features/planner/planner_service.dart';
import 'package:egyptory/features/planner/route_optimizer.dart'
    show DistanceMatrix;
import 'package:egyptory/features/planner/taste_picker.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

final monday = DateTime(2026, 1, 5); // a Monday

int hm(int h, [int m = 0]) => h * 60 + m;

GeoPoint at(double km) => GeoPoint(25.0 + km * 0.009, 32.0);

OpeningHours daily(int open, int close) => OpeningHours({
  for (final d in OpeningHours.days) d: [OpenWindow(open, close)],
});

Place sight(
  String id, {
  double km = 0,
  int visit = 60,
  List<String> tags = const [],
  OpeningHours? hours,
  bool featured = false,
}) => Place(
  id: id,
  cityId: 'luxor',
  nameEn: 'Name $id',
  nameAr: id,
  location: at(km),
  avgVisitMin: visit,
  tags: tags,
  featured: featured,
  hours: hours ?? daily(hm(6), hm(23)),
);

Place featuredRestaurant(String id, {double km = 0.3}) => Place(
  id: id,
  cityId: 'luxor',
  nameEn: 'Name $id',
  nameAr: id,
  location: at(km),
  type: PlaceType.restaurant,
  featured: true,
  tags: const ['street-food'],
  avgVisitMin: 60,
  hours: daily(hm(8), hm(23)),
);

Trip trip({
  Pace pace = Pace.medium,
  bool noFeatured = false,
  List<String> tastes = const ['street-food'],
  DateTime? start,
}) => Trip(
  id: 't',
  cityId: 'luxor',
  title: 'Test',
  startDate: start ?? monday,
  organizerId: 'u',
  pace: pace,
  noFeatured: noFeatured,
  mergedTastes: tastes,
);

PlanRequest request({
  Trip? t,
  int day = 0,
  List<List<String>> tastes = const [
    ['street-food'],
  ],
  Stop? after,
  List<String> avoid = const [],
}) => PlanRequest(
  trip: t ?? trip(),
  dayIndex: day,
  memberTastes: tastes,
  startAfter: after,
  avoidPlaceIds: avoid,
);

Future<List<List<int>>> straight(List<LatLng> pts) async => [
  for (final a in pts)
    [for (final b in pts) a == b ? 0 : Geo.meters(a, b).round()],
];

/// Counts reads, so the per-city cache can be checked.
class CountingRepo extends PlacesRepository {
  CountingRepo(super.db);
  int reads = 0;
  bool fail = false;

  @override
  Future<List<Place>> getPlacesInCity(String cityId) {
    reads++;
    if (fail) return Future.error(StateError('firestore is down'));
    return super.getPlacesInCity(cityId);
  }
}

class FixedPicker extends TastePicker {
  FixedPicker(this.ids, [this.source = PickSource.gemini]);
  final List<String> ids;
  final PickSource source;
  @override
  Future<PickResult> pickWithSource(PickRequest request) async =>
      PickResult(ids, source);
}

class ThrowingPicker extends TastePicker {
  @override
  Future<PickResult> pickWithSource(PickRequest request) =>
      throw StateError('picker blew up');
}

void main() {
  late FakeFirebaseFirestore firestore;
  late Db db;
  late CountingRepo repo;

  Future<void> seed(List<Place> places) async {
    for (final p in places) {
      await db.places.doc(p.id).set(p);
    }
  }

  setUp(() {
    firestore = FakeFirebaseFirestore();
    db = Db(firestore);
    repo = CountingRepo(db);
  });

  GeminiPlannerService service({
    TastePicker? picker,
    DistanceMatrix? matrix,
    bool premium = false,
    Future<List<Restaurant>> Function(String)? restaurants,
  }) => GeminiPlannerService(
    places: repo,
    picker: picker,
    matrix: matrix ?? straight,
    isPremium: () => premium,
    restaurants: restaurants ?? (_) async => const [],
  );

  List<Place> city() => [
    sight('a', km: 0, visit: 150, tags: const ['temples']),
    sight('b', km: 0.5, visit: 60, tags: const ['temples']),
    sight('c', km: 1.0, visit: 60),
    sight('d', km: 1.5, visit: 60),
    featuredRestaurant('terrace'),
  ];

  group('happy path', () {
    test('Gemini picks, code orders, the result is a day of Stops', () async {
      await seed(city());
      final s = service(picker: FixedPicker(['b', 'a', 'c']));
      final debug = await s.generateDetailed(request());
      expect(debug.source, PickSource.gemini);
      expect(debug.pickedIds, ['b', 'a', 'c']);
      final stops = debug.stops;
      expect(stops, isNotEmpty);
      expect(stops.map((x) => x.placeId).toSet(), containsAll(['a', 'b', 'c']));
      expect(stops.first.startTime, '09:00');
      expect(stops.every((x) => x.id.isEmpty), isTrue);
      expect(
        stops.every((x) => x.proposedBy == 'ai' && x.dayIndex == 0),
        isTrue,
      );
      expect([
        for (final x in stops) x.order,
      ], List.generate(stops.length, (i) => i));
      expect(stops.first.walkMinFromPrev, isNull);
      expect(stops.skip(1).every((x) => x.walkMinFromPrev != null), isTrue);
      expect(stops.firstWhere((x) => x.placeId == 'a').durationMin, 150);
      expect(stops.firstWhere((x) => x.placeId == 'a').placeName, 'Name a');
      // Times never go backwards.
      final starts = [for (final x in stops) x.startTime!];
      expect(starts, [...starts]..sort());
      expect(debug.scheduled, hasLength(stops.length));
    });

    test('generatePlan returns the same stops as generateDetailed', () async {
      await seed(city());
      final s = service(picker: FixedPicker(['a', 'b']));
      final plain = await s.generatePlan(request());
      final detailed = await s.generateDetailed(request());
      expect(
        [for (final x in plain) x.placeId],
        [for (final x in detailed.stops) x.placeId],
      );
    });

    test('mergeTastes uses the merger', () {
      final s = service();
      final r = s.mergeTastes(const [
        ['museums', 'nile'],
        ['nile'],
      ]);
      expect(r.merged, ['museums', 'nile']);
      expect(r.conflicts, ['1 of 2 picked Museums']);
    });

    test('the day is the trip start plus the day index (a place closed that weekday is skipped)', () async {
      const tueOnly = OpeningHours({
        'tue': [OpenWindow(540, 1020)],
      });
      await seed([sight('open'), sight('tuesday', hours: tueOnly)]);
      final s = service(picker: CodeTastePicker());
      expect(
        (await s.generateDetailed(request(day: 0))).stops.map((x) => x.placeId),
        ['open'],
      );
      expect(
        (await s.generateDetailed(request(day: 1))).stops
            .map((x) => x.placeId)
            .toSet(),
        {'open', 'tuesday'},
      );
    });

    test('the pace sets how many places are picked', () async {
      await seed([
        for (var i = 1; i <= 8; i++) sight('p$i', km: i * 0.1, visit: 30),
      ]);
      final s = service(picker: CodeTastePicker());
      expect(
        (await s.generatePlan(request(t: trip(pace: Pace.slow)))).length,
        4,
      );
      expect(
        (await s.generatePlan(request(t: trip(pace: Pace.fast)))).length,
        6,
      );
    });

    test('notes: taxi legs and waits are written on the stop', () async {
      await seed([
        sight('near', km: 0, visit: 60),
        sight('far', km: 6, visit: 60),
        sight('late', km: 6, visit: 60, hours: daily(hm(14), hm(20))),
      ]);
      final debug = await service(picker: FixedPicker(['near', 'far', 'late']))
          .generateDetailed(request());
      final far = debug.stops.firstWhere((x) => x.placeId == 'far');
      expect(far.note, contains('Taxi recommended'));
      final late = debug.stops.firstWhere((x) => x.placeId == 'late');
      expect(late.note, contains('Wait ~'));
    });

    test(
      'places that do not fit are reported with a reason, not silently lost',
      () async {
        await seed([for (var i = 1; i <= 5; i++) sight('p$i', visit: 180)]);
        final debug = await service(
          picker: FixedPicker(['p1', 'p2', 'p3', 'p4', 'p5']),
        ).generateDetailed(request(t: trip(pace: Pace.fast)));
        expect(debug.dropped, isNotEmpty);
        expect(debug.dropped.length, debug.notes.length);
        expect(debug.stops.length + debug.dropped.length, 5);
      },
    );
  });

  group('picking', () {
    test('a Gemini failure falls back to the code picker', () async {
      await seed(city());
      final picker = FallbackTastePicker(
        GeminiTastePicker(
          call: (_, _) async => throw Exception('quota exceeded'),
        ),
        CodeTastePicker(),
      );
      final debug = await service(picker: picker).generateDetailed(request());
      expect(debug.source, PickSource.code);
      expect(debug.stops, isNotEmpty);
    });

    test('PlanDebug carries the fallback reason, the candidate count and the prompt', () async {
      await seed(city());
      final picker = FallbackTastePicker(
        GeminiTastePicker(call: (_, _) async => 'not json'),
        CodeTastePicker(),
      );
      final debug = await service(picker: picker).generateDetailed(request());
      expect(debug.source, PickSource.code);
      expect(debug.fallbackReason, contains('invalid reply (unparseable'));
      expect(debug.candidatesSent, greaterThan(0));
      expect(debug.prompt, contains('You are choosing places'));
    });

    test('PlanDebug has no fallback reason when Gemini picked', () async {
      await seed(city());
      final picker = FallbackTastePicker(
        GeminiTastePicker(call: (_, _) async => '{"ids":["a","b","c","d"]}'),
        CodeTastePicker(),
      );
      final debug = await service(picker: picker).generateDetailed(request());
      expect(debug.source, PickSource.gemini);
      expect(debug.fallbackReason, isNull);
    });

    test('a picker that throws still gives a plan (code picker)', () async {
      await seed(city());
      final debug = await service(picker: ThrowingPicker())
          .generateDetailed(request());
      expect(debug.source, PickSource.code);
      expect(debug.stops, isNotEmpty);
    });

    test('the group\'s tastes steer the code picker', () async {
      await seed([
        sight('plain1'),
        sight('plain2'),
        sight('plain3'),
        sight('plain4'),
        sight('plain5'),
        sight('temple1', tags: const ['temples']),
        sight('temple2', tags: const ['temples']),
      ]);
      final debug = await service(picker: CodeTastePicker()).generateDetailed(
        request(
          t: trip(pace: Pace.slow),
          tastes: const [
            ['temples'],
          ],
        ),
      );
      expect(debug.pickedIds, containsAll(['temple1', 'temple2']));
    });

    test('with no member tastes the trip\'s merged tastes are used', () async {
      await seed([
        for (var i = 1; i <= 5; i++) sight('plain$i'),
        sight('temple1', tags: const ['temples']),
      ]);
      final debug = await service(picker: CodeTastePicker()).generateDetailed(
        request(
          t: trip(pace: Pace.slow, tastes: const ['temples']),
          tastes: const [],
        ),
      );
      expect(debug.pickedIds, contains('temple1'));
    });
  });

  group('requests', () {
    test('avoidPlaceIds are respected', () async {
      await seed(city());
      final debug = await service(picker: CodeTastePicker())
          .generateDetailed(request(avoid: ['a', 'b']));
      expect(
        debug.stops.map((x) => x.placeId),
        isNot(anyOf(contains('a'), contains('b'))),
      );
      expect(debug.stops, isNotEmpty);
    });

    test('startAfter: starts after that stop, from its place, without repeating it', () async {
      await seed(city());
      const after = Stop(
        id: 's1',
        dayIndex: 0,
        order: 2,
        placeId: 'a',
        placeName: 'Name a',
        startTime: '10:00',
        durationMin: 90,
      );
      final debug = await service(picker: CodeTastePicker())
          .generateDetailed(request(after: after));
      final stops = debug.stops;
      expect(stops, isNotEmpty);
      expect(stops.map((x) => x.placeId), isNot(contains('a')));
      expect(
        stops.first.startTime!.compareTo('11:30') >= 0,
        isTrue,
        reason: '10:00 + 90 min = 11:30',
      );
      expect(stops.first.order, 3);
      expect(
        stops.first.walkMinFromPrev,
        isNotNull,
      ); // measured from the kept stop
    });

    test(
      'startAfter without a start time restarts at the default morning start',
      () async {
        await seed(city());
        const after = Stop(
          id: 's1',
          dayIndex: 0,
          order: 0,
          placeId: 'zzz',
          placeName: '?',
          durationMin: 0,
        );
        final debug = await service(picker: CodeTastePicker())
            .generateDetailed(request(after: after));
        expect(debug.stops.first.startTime, '09:00');
      },
    );

    test('an empty city gives no stops', () async {
      expect(await service().generatePlan(request()), isEmpty);
    });

    test('no candidates (everything closed that day) gives no stops', () async {
      await seed([sight('x', hours: const OpeningHours({}))]);
      expect(await service().generatePlan(request()), isEmpty);
    });
  });

  group('featured restaurants', () {
    test(
      'a featured restaurant is added, labelled, and flagged on the Stop',
      () async {
        await seed(city());
        final debug = await service(
          picker: FixedPicker(['a', 'b']),
          restaurants: (_) async => [
            Restaurant(
              id: 'terrace-row',
              ownerId: 'owner',
              placeId: 'terrace',
              cityId: 'luxor',
              name: 'Terrace',
              featuredUntil: DateTime.now().add(const Duration(days: 30)),
            ),
          ],
        ).generateDetailed(request());
        expect(debug.featuredInserted, isTrue);
        expect(debug.featuredId, 'terrace');
        final stop = debug.stops.firstWhere((x) => x.placeId == 'terrace');
        expect(stop.isFeatured, isTrue);
        expect(stop.note, startsWith('Featured'));
      },
    );

    Restaurant listed(String placeId) => Restaurant(
      id: '$placeId-row',
      ownerId: 'owner',
      placeId: placeId,
      cityId: 'luxor',
      name: placeId,
      featuredUntil: DateTime.now().add(const Duration(days: 30)),
    );

    test('the same featured restaurant never appears on two days when another one exists', () async {
      await seed([
        ...city(),
        featuredRestaurant('terrace2', km: 0.4),
        // Day 2 avoids all of day 1's stops, so it needs sights of its own.
        sight('e', km: 0.6, visit: 60),
        sight('f', km: 0.8, visit: 60),
        sight('g', km: 1.2, visit: 60),
      ]);
      final svc = service(
        picker: CodeTastePicker(),
        restaurants: (_) async => [listed('terrace'), listed('terrace2')],
      );
      final day0 = await svc.generateDetailed(request());
      expect(day0.featuredInserted, isTrue);
      // Day 2 avoids every place of day 1, as Create trip does.
      final day1 = await svc.generateDetailed(request(day: 1, avoid: [for (final s in day0.stops) s.placeId]));
      expect(day1.featuredInserted, isTrue, reason: 'there is another featured restaurant to use');
      expect(day1.featuredId, isNot(day0.featuredId));
      expect({day0.featuredId, day1.featuredId}, {'terrace', 'terrace2'});
      expect(day1.stops.map((s) => s.placeId), isNot(contains(day0.featuredId)));
    });

    test('with only one featured restaurant it is used on day 1 and left out on day 2', () async {
      await seed(city());
      final svc = service(picker: CodeTastePicker(), restaurants: (_) async => [listed('terrace')]);
      final day0 = await svc.generateDetailed(request());
      expect(day0.featuredId, 'terrace');
      final day1 = await svc.generateDetailed(request(day: 1, avoid: [for (final s in day0.stops) s.placeId]));
      expect(day1.featuredInserted, isFalse);
      expect(day1.stops.map((s) => s.placeId), isNot(contains('terrace')));
      expect(day1.stops.any((s) => s.isFeatured), isFalse);
    });

    test('never when the trip is premium (noFeatured)', () async {
      await seed(city());
      final debug = await service(picker: CodeTastePicker())
          .generateDetailed(request(t: trip(noFeatured: true)));
      expect(debug.featuredInserted, isFalse);
      expect(debug.stops.any((x) => x.isFeatured), isFalse);
      expect(debug.stops.map((x) => x.placeId), isNot(contains('terrace')));
    });

    test('never when the user is premium', () async {
      await seed(city());
      final debug = await service(
        picker: CodeTastePicker(),
        premium: true,
      ).generateDetailed(request());
      expect(debug.featuredInserted, isFalse);
      expect(debug.stops.any((x) => x.isFeatured), isFalse);
    });

    test('a featured place that is not a restaurant is also removed for premium trips', () async {
      await seed([sight('plain'), sight('promoted', featured: true)]);
      final debug = await service(picker: CodeTastePicker())
          .generateDetailed(request(t: trip(noFeatured: true)));
      expect(debug.stops.map((x) => x.placeId), ['plain']);
    });

    test(
      'the restaurant\'s featured meals come from the restaurants collection',
      () async {
        await seed(city());
        Restaurant doc(List<MealSlot> slots) => Restaurant(
          id: 'r',
          ownerId: 'o',
          placeId: 'terrace',
          cityId: 'luxor',
          name: 'Terrace',
          featuredSlots: slots,
          featuredUntil: DateTime.now().add(const Duration(days: 30)),
        );
        final dinnerOnly = service(
          picker: FixedPicker(['a', 'b']),
          restaurants: (_) async => [
            doc([MealSlot.dinner]),
          ],
        );
        expect(
          (await dinnerOnly.generateDetailed(request())).featuredInserted,
          isFalse,
        );
        final lunch = service(
          picker: FixedPicker(['a', 'b']),
          restaurants: (_) async => [
            doc([MealSlot.lunch]),
          ],
        );
        expect(
          (await lunch.generateDetailed(request())).featuredInserted,
          isTrue,
        );
      },
    );

    test(
      'an unreadable restaurants collection skips featuring but keeps the plan',
      () async {
        await seed(city());
        final s = service(
          picker: FixedPicker(['a', 'b']),
          restaurants: (_) => throw StateError('permission denied'),
        );
        final debug = await s.generateDetailed(request());
        expect(debug.featuredInserted, isFalse);
        expect(debug.stops, isNotEmpty);
      },
    );
  });

  group('robustness', () {
    test(
      'a matrix that throws falls back to straight-line distances',
      () async {
        await seed(city());
        final s = service(
          picker: FixedPicker(['a', 'b', 'c']),
          matrix: (_) async => throw Exception('osrm down'),
        );
        final stops = await s.generatePlan(request());
        expect(stops, isNotEmpty);
        expect(stops.skip(1).any((x) => (x.walkMinFromPrev ?? 0) > 0), isTrue);
      },
    );

    test(
      'a failing places read gives an empty plan, never an exception',
      () async {
        await seed(city());
        repo.fail = true;
        expect(await service().generatePlan(request()), isEmpty);
        expect((await service().generateDetailed(request())).stops, isEmpty);
      },
    );

    test('a failed read is not remembered', () async {
      await seed(city());
      final s = service(picker: CodeTastePicker());
      repo.fail = true;
      expect(await s.generatePlan(request()), isEmpty);
      repo.fail = false;
      expect(await s.generatePlan(request()), isNotEmpty);
    });

    test('a throwing isPremium callback counts as not premium', () async {
      await seed(city());
      final s = GeminiPlannerService(
        places: repo,
        picker: FixedPicker(['a', 'b']),
        matrix: straight,
        isPremium: () => throw StateError('no session'),
      );
      expect((await s.generateDetailed(request())).stops, isNotEmpty);
    });

    test('every error at once still returns a list', () async {
      repo.fail = true;
      final s = GeminiPlannerService(
        places: repo,
        picker: ThrowingPicker(),
        matrix: (_) => throw StateError('x'),
        isPremium: () => throw StateError('y'),
        restaurants: (_) => throw StateError('z'),
      );
      expect(await s.generatePlan(request()), isEmpty);
    });

    test('a request with odd values does not throw', () async {
      await seed(city());
      final s = service(picker: CodeTastePicker());
      expect(await s.generatePlan(request(day: 400)), isA<List<Stop>>());
      expect(await s.generatePlan(request(day: -1)), isA<List<Stop>>());
      expect(
        await s.generatePlan(request(tastes: const [[], []])),
        isA<List<Stop>>(),
      );
    });
  });

  group('caching', () {
    test(
      'the second plan for a city does not read places or ask OSRM again',
      () async {
        await seed(city());
        var matrixCalls = 0;
        final s = service(
          picker: FixedPicker(['a', 'b', 'c']),
          matrix: (pts) {
            matrixCalls++;
            return straight(pts);
          },
        );
        final first = await s.generatePlan(request());
        final callsAfterFirst = matrixCalls;
        expect(callsAfterFirst, greaterThan(0));
        expect(repo.reads, 1);

        final second = await s.generatePlan(request());
        expect(
          matrixCalls,
          callsAfterFirst,
          reason: 'the distances were cached',
        );
        expect(repo.reads, 1, reason: 'the city\'s places were cached');
        expect(s.matrixCache.hits, greaterThan(0));
        expect(
          [for (final x in second) x.placeId],
          [for (final x in first) x.placeId],
        );
      },
    );

    test('a different day in the same city reuses the distances', () async {
      await seed(city());
      var matrixCalls = 0;
      final s = service(
        picker: FixedPicker(['a', 'b']),
        matrix: (pts) {
          matrixCalls++;
          return straight(pts);
        },
      );
      await s.generatePlan(request(day: 0));
      final calls = matrixCalls;
      await s.generatePlan(request(day: 1));
      expect(matrixCalls, calls);
    });

    test('clearCache forgets places and distances', () async {
      await seed(city());
      final s = service(picker: CodeTastePicker());
      await s.generatePlan(request());
      s.clearCache();
      await s.generatePlan(request());
      expect(repo.reads, 2);
    });
  });

  group('CachingMatrix', () {
    const a = LatLng(25.0, 32.0),
        b = LatLng(25.01, 32.0),
        c = LatLng(25.02, 32.0);

    test(
      'answers the same points in any order, and subsets, from memory',
      () async {
        var calls = 0;
        final cache = CachingMatrix((pts) {
          calls++;
          return straight(pts);
        });
        final first = await cache([a, b, c]);
        expect(calls, 1);
        final reversed = await cache([c, b, a]);
        expect(calls, 1);
        expect(reversed[0][2], first[2][0]); // c -> a
        final subset = await cache([a, c]);
        expect(calls, 1);
        expect(subset[0][1], first[0][2]);
        expect(cache.hits, 2);
        expect(cache.misses, 1);
      },
    );

    test('a new point goes to the server', () async {
      var calls = 0;
      final cache = CachingMatrix((pts) {
        calls++;
        return straight(pts);
      });
      await cache([a, b]);
      await cache([a, b, c]);
      expect(calls, 2);
    });

    test('an error is passed on and nothing is cached', () async {
      var fail = true;
      final cache = CachingMatrix((pts) async {
        if (fail) throw StateError('down');
        return straight(pts);
      });
      await expectLater(cache([a, b]), throwsStateError);
      fail = false;
      expect((await cache([a, b]))[0][1], greaterThan(0));
      expect(cache.misses, 2);
    });

    test('a malformed answer is returned but not cached', () async {
      var calls = 0;
      final cache = CachingMatrix((pts) async {
        calls++;
        return [
          [0],
        ];
      });
      await cache([a, b]);
      await cache([a, b]);
      expect(calls, 2);
    });
  });

  group('CachingMatrix.checked', () {
    const a = LatLng(25.0, 32.0), b = LatLng(25.01, 32.0);

    test('a fallback answer is not cached', () async {
      final cache = CachingMatrix.checked(
        (pts) async => RoadDistances(await straight(pts), fromServer: false),
      );
      final first = await cache([a, b]);
      expect(first[0][1], greaterThan(0)); // still used for this plan
      expect(cache.hits, 0);
      await cache([a, b]);
      expect(cache.hits, 0);
      expect(cache.misses, 2);
    });

    test(
      'the next call retries OSRM and caches once it answers for real',
      () async {
        var calls = 0;
        var up = false;
        final cache = CachingMatrix.checked((pts) async {
          calls++;
          return RoadDistances(await straight(pts), fromServer: up);
        });
        await cache([a, b]);
        await cache([a, b]);
        expect(calls, 2); // both went to OSRM
        up = true;
        await cache([a, b]);
        expect(calls, 3);
        await cache([a, b]);
        expect(calls, 3); // now from memory
        expect(cache.hits, 1);
      },
    );

    test('a real answer is cached', () async {
      var calls = 0;
      final cache = CachingMatrix.checked((pts) async {
        calls++;
        return RoadDistances(await straight(pts), fromServer: true);
      });
      await cache([a, b]);
      await cache([b, a]);
      expect(calls, 1);
      expect(cache.hits, 1);
    });

    test(
      'with OsrmService: a failing server is retried, a working one cached',
      () async {
        var up = false;
        var requests = 0;
        final osrm = OsrmService(
          client: MockClient((req) async {
            requests++;
            if (!up) return http.Response('nope', 500);
            return http.Response('{"distances":[[0,1000],[1000,0]]}', 200);
          }),
        );
        final cache = CachingMatrix.checked(osrm.roadDistances);
        final down = await cache([a, b]);
        expect(down[0][1], Geo.meters(a, b).round()); // estimate used
        await cache([a, b]);
        expect(requests, 2);
        up = true;
        expect((await cache([a, b]))[0][1], 1000);
        await cache([a, b]);
        expect(requests, 3);
      },
    );
  });

  group('the app provider', () {
    test(
      'buildPlannerService gives the AI planner, or the stub on request',
      () {
        final places = PlacesRepository(db);
        final gemini = GeminiClient();
        final osrm = OsrmService();
        expect(
          buildPlannerService(places, gemini: gemini, osrm: osrm, stub: false),
          isA<GeminiPlannerService>(),
        );
        expect(
          buildPlannerService(places, gemini: gemini, osrm: osrm, stub: true),
          isA<StubPlannerService>(),
        );
      },
    );

    testWidgets(
      'the module providers register the Gemini planner, wired to the session',
      (tester) async {
        final auth = MockFirebaseAuth();
        final session = SessionState(auth: auth, db: db);
        addTearDown(session.dispose);
        late PlannerService planner;
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              Provider<Db>.value(value: db),
              Provider<GeminiClient>(create: (_) => GeminiClient()),
              Provider<OsrmService>(create: (_) => OsrmService()),
              ChangeNotifierProvider<SessionState>.value(value: session),
              ...exploreModuleProviders,
            ],
            child: Builder(
              builder: (context) {
                planner = context.read<PlannerService>();
                return const SizedBox();
              },
            ),
          ),
        );
        expect(
          useStubPlanner,
          isFalse,
          reason: 'the stub is only for --dart-define=STUB_PLANNER=true',
        );
        expect(planner, isA<GeminiPlannerService>());
        expect(
          (planner as GeminiPlannerService).isPremium!(),
          isFalse,
        ); // reads SessionState.isPremium
      },
    );
  });
}
