import 'package:cloud_firestore/cloud_firestore.dart' show GeoPoint;
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/firestore/firestore_paths.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/services/gemini_client.dart';
import 'package:egyptory/core/services/location_service.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/explore/today/today_logic.dart';
import 'package:egyptory/features/explore/today/today_planner.dart';
import 'package:egyptory/features/planner/gemini_planner_service.dart';
import 'package:egyptory/features/planner/taste_picker.dart';
import 'package:egyptory/features/snap/gemini_snap_service.dart'
    show AiUsageCounter;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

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
}) => Place(
  id: id,
  cityId: 'luxor',
  nameEn: 'Name $id',
  nameAr: id,
  location: at(km),
  avgVisitMin: visit,
  tags: tags,
  hours: daily(hm(6), hm(23)),
);

Place restaurant(String id, {double km = 0.3, bool featured = true}) => Place(
  id: id,
  cityId: 'luxor',
  nameEn: 'Name $id',
  nameAr: id,
  location: at(km),
  type: PlaceType.restaurant,
  featured: featured,
  tags: const ['street-food'],
  avgVisitMin: 60,
  hours: daily(hm(8), hm(23)),
);

Future<List<List<int>>> straight(List<LatLng> pts) async => [
  for (final a in pts)
    [for (final b in pts) a == b ? 0 : Geo.meters(a, b).round()],
];

/// A "Gemini" that picks the first [n] candidates and remembers the tastes it was asked about.
class RecordingPicker extends TastePicker {
  RecordingPicker({this.source = PickSource.gemini});
  final PickSource source;
  List<String> lastTastes = const [];
  Pace? lastPace;
  int calls = 0;

  @override
  Future<PickResult> pickWithSource(PickRequest request) async {
    calls++;
    lastTastes = request.mergedTastes;
    lastPace = request.pace;
    final ids = [
      for (final c in request.candidates.take(request.target)) c.place.id,
    ];
    return PickResult(ids, source);
  }
}

class ThrowingPicker extends TastePicker {
  @override
  Future<PickResult> pickWithSource(PickRequest request) =>
      throw StateError('gemini is down');
}

class FakeGemini extends GeminiClient {
  int calls = 0;
  @override
  Future<String> text(
    String prompt, {
    String? system,
    double temperature = 0.3,
  }) async {
    calls++;
    return 'ok';
  }
}

void main() {
  late Db db;
  late PlacesRepository repo;

  const luxor = TodayCity(
    id: 'luxor',
    nameEn: 'Luxor',
    nameAr: 'الأقصر',
    center: LatLng(25.0, 32.0),
  );
  const cairo = TodayCity(
    id: 'cairo',
    nameEn: 'Cairo',
    nameAr: 'القاهرة',
    center: LatLng(30.04, 31.23),
  );

  setUp(() {
    db = Db(FakeFirebaseFirestore());
    repo = PlacesRepository(db);
  });

  Future<void> seed(List<Place> places) async {
    for (final p in places) {
      await db.places.doc(p.id).set(p);
    }
  }

  GeminiPlannerService planner(TastePicker picker) =>
      GeminiPlannerService(places: repo, picker: picker, matrix: straight);

  TodayRequest req({
    LatLng? start,
    int budget = halfDayMinutes,
    int startMinute = 9 * 60,
    Set<TodayMood> moods = const {},
    List<String> avoid = const [],
  }) => TodayRequest(
    cityId: 'luxor',
    start: TodayStart(point: start ?? luxor.center, fromHere: start != null),
    inputs: TodayInputs(
      budgetMin: budget,
      startMinute: startMinute,
      moods: moods,
    ),
    now: DateTime(2026, 1, 5),
    avoidPlaceIds: avoid,
  );

  group('rules', () {
    test('the start time is now rounded up to the next half hour, kept between 08:00 and 18:00', () {
      expect(defaultTodayStart(DateTime(2026, 1, 5, 10, 10)), 10 * 60 + 30);
      expect(defaultTodayStart(DateTime(2026, 1, 5, 10, 30)), 10 * 60 + 30);
      expect(defaultTodayStart(DateTime(2026, 1, 5, 10, 31)), 11 * 60);
      expect(defaultTodayStart(DateTime(2026, 1, 5, 3, 0)), todayEarliestStart);
      expect(defaultTodayStart(DateTime(2026, 1, 5, 22, 15)), todayLatestStart);
      expect(stepTodayStart(todayLatestStart, 1), todayLatestStart);
      expect(stepTodayStart(todayEarliestStart, -1), todayEarliestStart);
      expect(stepTodayStart(9 * 60, 1), 9 * 60 + 30);
      expect(clockLabel(9 * 60 + 5), '09:05');
    });

    test('at most two moods are on; a third drops the oldest', () {
      var i = const TodayInputs(startMinute: 540);
      i = i.toggled(TodayMood.foodie).toggled(TodayMood.history);
      expect(i.moods, {TodayMood.foodie, TodayMood.history});
      i = i.toggled(TodayMood.photos);
      expect(i.moods, {TodayMood.history, TodayMood.photos});
      i = i.toggled(TodayMood.history);
      expect(i.moods, {TodayMood.photos});
    });

    test('moods turn into the real taste tags, and "Slow and relaxed" slows the pace', () {
      expect(moodTags([TodayMood.foodie]), ['street-food', 'bazaars']);
      expect(moodTags([TodayMood.photos, TodayMood.relaxed]), [
        'photography',
        'sunsets',
        'slow-pace',
        'nile',
      ]);
      expect(paceFor([TodayMood.relaxed]), Pace.slow);
      expect(paceFor([TodayMood.foodie]), Pace.medium);
      expect(paceFor(const []), Pace.medium);
    });

    test('a traveler farther than 25 km from every city has no nearest city; the start is then the centre', () {
      expect(
        nearestTodayCity(const LatLng(25.01, 32.0), [luxor, cairo])!.city.id,
        'luxor',
      );
      expect(
        nearestTodayCity(const LatLng(27.0, 31.0), [luxor, cairo]),
        isNull,
      );
      expect(nearestTodayCity(const LatLng(25.0, 32.0), const []), isNull);
      expect(
        startFor(
          city: luxor,
          position: const LatLng(25.01, 32.0),
          simulated: true,
        ).fromHere,
        isTrue,
      );
      final far = startFor(city: luxor, position: const LatLng(27.0, 31.0));
      expect(far.fromHere, isFalse);
      expect(far.point, luxor.center);
      expect(startFor(city: luxor).point, luxor.center);
    });
  });

  group('planning', () {
    test('the first stop is the one nearest the start', () async {
      await seed([
        sight('far', km: 4),
        sight('mid', km: 2),
        sight('near', km: 0.2),
      ]);
      // The start is by "near"; the code plan must open with it.
      final result = await TodayPlanner(code: planner(CodeTastePicker()))
          .plan(req(start: at(0.1).toLatLng()));
      expect(result.placeIds.first, 'near');
      expect(
        result.stops.first.legMeters,
        lessThan(result.stops.last.legMeters + 1),
      );
      expect(result.stops.first.legMeters, greaterThan(0));
    });

    test('the day fits in the time budget', () async {
      await seed([
        for (var i = 0; i < 8; i++) sight('p$i', km: i * 0.3, visit: 90),
      ]);
      final p = TodayPlanner(code: planner(CodeTastePicker()));
      final half = await p.plan(req(budget: halfDayMinutes));
      expect(half.stops, isNotEmpty);
      // Every stop after the first begins inside the budget.
      for (final s in half.stops.skip(1)) {
        expect(
          s.scheduled.arriveMin,
          lessThanOrEqualTo(9 * 60 + halfDayMinutes),
        );
      }
      final full = await p.plan(req(budget: fullDayMinutes));
      expect(full.stops.length, greaterThanOrEqualTo(half.stops.length));
      expect(half.totalMinutes, greaterThan(0));
    });

    test('the mood decides which tastes go to Gemini, and "Slow and relaxed" slows the pace', () async {
      await seed([
        sight('a', tags: const ['street-food']),
        sight('b', km: 0.5, tags: const ['ancient-history']),
      ]);
      final picker = RecordingPicker();
      final p = TodayPlanner(
        ai: planner(picker),
        code: planner(CodeTastePicker()),
      );
      await p.plan(req(moods: {TodayMood.foodie}));
      expect(picker.lastTastes, containsAll(['street-food', 'bazaars']));
      expect(picker.lastTastes, isNot(contains('ancient-history')));
      expect(picker.lastPace, Pace.medium);
      await p.plan(req(moods: {TodayMood.history, TodayMood.relaxed}));
      expect(picker.lastTastes, containsAll(['ancient-history', 'slow-pace']));
      expect(picker.lastTastes, isNot(contains('street-food')));
      expect(picker.lastPace, Pace.slow);
    });

    test('Gemini picks: no fallback note', () async {
      await seed([sight('a'), sight('b', km: 0.4)]);
      final result = await TodayPlanner(
        ai: planner(RecordingPicker()),
        code: planner(CodeTastePicker()),
      ).plan(req());
      expect(result.usedGemini, isTrue);
      expect(result.aiFailed, isFalse);
    });

    test('Gemini fails: the code plan answers, flagged as AI failed, with no reasons', () async {
      await seed([sight('a'), sight('b', km: 0.4)]);
      final result = await TodayPlanner(
        ai: planner(ThrowingPicker()),
        code: planner(CodeTastePicker()),
      ).plan(req());
      expect(result.stops, isNotEmpty);
      expect(result.aiFailed, isTrue);
      expect(result.usedGemini, isFalse);
      expect(result.stops.every((s) => !s.hasReason), isTrue);
    });

    test(
      'the picker itself falling back to code counts as an AI failure too',
      () async {
        await seed([sight('a'), sight('b', km: 0.4)]);
        final result = await TodayPlanner(
          ai: planner(RecordingPicker(source: PickSource.code)),
          code: planner(CodeTastePicker()),
        ).plan(req());
        expect(result.aiFailed, isTrue);
        expect(result.usedGemini, isFalse);
      },
    );

    test(
      'no AI configured (STUB_PLANNER): a code plan, and no failure note',
      () async {
        await seed([sight('a'), sight('b', km: 0.4)]);
        final result = await TodayPlanner(code: planner(CodeTastePicker()))
            .plan(req());
        expect(result.stops, isNotEmpty);
        expect(result.aiFailed, isFalse);
      },
    );

    test('a city with no places is an empty result, not an error', () async {
      final result = await TodayPlanner(
        ai: planner(RecordingPicker()),
        code: planner(CodeTastePicker()),
      ).plan(req());
      expect(result.isEmpty, isTrue);
    });

    test('Replan: the previous stops are avoided, so the featured restaurant is not repeated', () async {
      await seed([
        for (var i = 0; i < 6; i++) sight('s$i', km: i * 0.2),
        restaurant('terrace'),
        restaurant('garden', km: 0.4),
      ]);
      final p = TodayPlanner(code: planner(CodeTastePicker()));
      final first = await p.plan(
        req(budget: fullDayMinutes, moods: {TodayMood.foodie}),
      );
      final featuredFirst = first.stops
          .where((s) => s.place.featured)
          .map((s) => s.place.id)
          .toSet();
      final second = await p.plan(
        req(
          budget: fullDayMinutes,
          moods: {TodayMood.foodie},
          avoid: first.placeIds,
        ),
      );
      final featuredSecond = second.stops
          .where((s) => s.place.featured)
          .map((s) => s.place.id)
          .toSet();
      expect(featuredFirst.intersection(featuredSecond), isEmpty);
      expect(
        second.placeIds.toSet().intersection(first.placeIds.toSet()),
        isEmpty,
      );
    });
  });

  group('daily limit', () {
    test('every Gemini call takes one from the daily allowance; at the limit Gemini is not called', () async {
      final gemini = FakeGemini();
      final usage = AiUsageCounter(
        db: db,
        uid: () => 'u1',
        now: () => DateTime(2026, 1, 5),
      );
      final counted = CountedGeminiClient(gemini, usage);
      expect(await counted.text('hi'), 'ok');
      expect(gemini.calls, 1);
      final doc = await db.aiUsage
          .doc(DocIds.aiUsage('u1', DateTime(2026, 1, 5)))
          .get();
      expect(doc.data()!['count'], 1);

      await db.aiUsage.doc(DocIds.aiUsage('u1', DateTime(2026, 1, 5))).set({
        'count': 1000,
      });
      await expectLater(counted.text('again'), throwsA(isA<AiLimitReached>()));
      expect(gemini.calls, 1);
    });

    test('signed out: no Gemini call', () async {
      final gemini = FakeGemini();
      final counted = CountedGeminiClient(
        gemini,
        AiUsageCounter(db: db, uid: () => null),
      );
      await expectLater(counted.text('hi'), throwsA(isA<AiLimitReached>()));
      expect(gemini.calls, 0);
    });
  });
}

extension on GeoPoint {
  LatLng toLatLng() => LatLng(latitude, longitude);
}
