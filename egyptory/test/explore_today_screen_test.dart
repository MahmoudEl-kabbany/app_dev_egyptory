import 'package:cloud_firestore/cloud_firestore.dart' show GeoPoint;
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/services/location_service.dart';
import 'package:egyptory/core/theme/app_theme.dart';
import 'package:egyptory/core/widgets/widgets.dart' show TagChip;
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/explore/screens/explore_today_screen.dart';
import 'package:egyptory/features/explore/today/today_planner.dart';
import 'package:egyptory/features/planner/gemini_planner_service.dart';
import 'package:egyptory/features/planner/taste_picker.dart';
import 'package:egyptory/features/snap/snap_context.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

/// 2026-01-05 is a Monday, 10:10: the default start is 10:30.
final monday = DateTime(2026, 1, 5, 10, 10);

OpeningHours daily() => OpeningHours({
  for (final d in OpeningHours.days) d: [const OpenWindow(6 * 60, 23 * 60)],
});

Place sight(
  String id,
  String name,
  double dLat, {
  List<String> tags = const [],
  PlaceType type = PlaceType.monument,
  bool featured = false,
}) => Place(
  id: id,
  cityId: 'luxor',
  nameEn: name,
  nameAr: 'اسم',
  location: GeoPoint(25.70 + dLat, 32.64),
  type: type,
  tags: tags,
  featured: featured,
  avgVisitMin: 60,
  hours: daily(),
);

Future<List<List<int>>> straight(List<LatLng> pts) async => [
  for (final a in pts)
    [for (final b in pts) a == b ? 0 : Geo.meters(a, b).round()],
];

/// Plans like the code planner and remembers what it was asked.
class SpyPlanner extends TodayPlanner {
  SpyPlanner(GeminiPlannerService code) : super(code: code);
  final requests = <TodayRequest>[];
  final results = <TodayResult>[];

  @override
  Future<TodayResult> plan(TodayRequest r) async {
    requests.add(r);
    final result = await super.plan(r);
    results.add(result);
    return result;
  }
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  late Db db;
  late PlacesRepository repo;
  late SimulatedLocation sim;
  final visited = <String>[];

  setUp(() async {
    db = Db(FakeFirebaseFirestore());
    repo = PlacesRepository(db);
    sim = SimulatedLocation();
    visited.clear();
    await db.cities
        .doc('luxor')
        .set(
          const City(
            id: 'luxor',
            nameEn: 'Luxor',
            nameAr: 'الأقصر',
            center: GeoPoint(25.70, 32.64),
          ),
        );
    await db.cities
        .doc('cairo')
        .set(
          const City(
            id: 'cairo',
            nameEn: 'Cairo',
            nameAr: 'القاهرة',
            center: GeoPoint(30.04, 31.23),
          ),
        );
    for (final p in [
      sight(
        'karnak',
        'Karnak Temple',
        0,
        tags: ['ancient-history'],
        type: PlaceType.temple,
      ),
      sight(
        'souk',
        'Luxor Souk',
        0.004,
        tags: ['street-food', 'bazaars'],
        type: PlaceType.market,
      ),
      sight(
        'museum',
        'Luxor Museum',
        0.008,
        tags: ['museums'],
        type: PlaceType.museum,
      ),
    ]) {
      await db.places.doc(p.id).set(p);
    }
    await db.places
        .doc('cairo-mosque')
        .set(
          Place(
            id: 'cairo-mosque',
            cityId: 'cairo',
            nameEn: 'Al-Azhar',
            nameAr: 'الأزهر',
            location: const GeoPoint(30.045, 31.263),
            avgVisitMin: 60,
            hours: daily(),
          ),
        );
  });

  TodayPlanner planner() => TodayPlanner(
    code: GeminiPlannerService(
      places: repo,
      picker: CodeTastePicker(),
      matrix: straight,
    ),
  );

  Future<void> pump(
    WidgetTester tester, {
    String? cityId = 'luxor',
    double scale = 1.3,
    TodayPlanner? todayPlanner,
  }) async {
    tester.view.physicalSize = const Size(360, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/explore/today',
      routes: [
        GoRoute(
          path: '/explore',
          builder: (_, _) => const Scaffold(body: Text('EXPLORE HOME')),
        ),
        GoRoute(
          path: '/explore/today',
          builder: (_, _) =>
              ExploreTodayScreen(cityId: cityId, now: () => monday),
        ),
        GoRoute(
          path: '/snap/location',
          builder: (_, s) {
            visited.add(s.uri.toString());
            return const Scaffold(body: Text('LOCATION MAP'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<PlacesRepository>.value(value: repo),
          ChangeNotifierProvider<SimulatedLocation>.value(value: sim),
          ChangeNotifierProvider<LocationService>(
            create: (_) => LocationService(
              simulated: true,
              start: const LatLng(25.70, 32.64),
            ),
          ),
          Provider<TodayPlanner>.value(value: todayPlanner ?? planner()),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          theme: AppTheme.light('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'the input card at 360 px and 1.3x text: chips, start time, plan button, no overflow',
    (tester) async {
      await pump(tester);
      expect(find.byKey(const ValueKey('todayInputCard')), findsOneWidget);
      expect(find.byKey(const ValueKey('todayHalfDay')), findsOneWidget);
      expect(find.byKey(const ValueKey('todayFullDay')), findsOneWidget);
      for (final m in ['relaxed', 'foodie', 'history', 'photos', 'gems']) {
        expect(find.byKey(ValueKey('todayMood-$m')), findsOneWidget);
      }
      expect(find.text('TODAY IN LUXOR'), findsOneWidget);
      // 10:10 rounds up to 10:30.
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('todayStartTime'))).data,
        '10:30',
      );
      await tester.tap(find.byKey(const ValueKey('todayLater')));
      await tester.pump();
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('todayStartTime'))).data,
        '11:00',
      );
      expect(find.byKey(const ValueKey('todayPlanButton')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a third mood replaces the first one (two at most)', (
    tester,
  ) async {
    await pump(tester);
    for (final m in ['foodie', 'history', 'photos']) {
      await tester.ensureVisible(find.byKey(ValueKey('todayMood-$m')));
      await tester.tap(find.byKey(ValueKey('todayMood-$m')));
      await tester.pump();
    }
    expect(
      tester
          .widget<TagChip>(find.byKey(const ValueKey('todayMood-foodie')))
          .selected,
      isFalse,
    );
    expect(
      tester
          .widget<TagChip>(find.byKey(const ValueKey('todayMood-history')))
          .selected,
      isTrue,
    );
    expect(
      tester
          .widget<TagChip>(find.byKey(const ValueKey('todayMood-photos')))
          .selected,
      isTrue,
    );
  });

  testWidgets(
    '"Plan my day" shows the timeline at 360 px and 1.3x text: header, totals, stops, replan',
    (tester) async {
      await pump(tester);
      await tester.ensureVisible(find.byKey(const ValueKey('todayPlanButton')));
      await tester.tap(find.byKey(const ValueKey('todayPlanButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('todayResult')), findsOneWidget);
      expect(find.byKey(const ValueKey('todayTotals')), findsOneWidget);
      expect(find.text('Karnak Temple'), findsOneWidget);
      expect(find.byKey(const ValueKey('todayReplanButton')), findsOneWidget);
      // A code plan from the stub planner has no reasons and no failure note.
      expect(find.byKey(const ValueKey('todayAiFailed')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Replan asks again with the previous stops to avoid, and shows the new day',
    (tester) async {
      for (var i = 0; i < 8; i++) {
        final p = sight('extra$i', 'Extra place $i', 0.012 + i * 0.002);
        await db.places.doc(p.id).set(p);
      }
      final spy = SpyPlanner(
        GeminiPlannerService(
          places: repo,
          picker: CodeTastePicker(),
          matrix: straight,
        ),
      );
      await pump(tester, todayPlanner: spy);
      await tester.ensureVisible(find.byKey(const ValueKey('todayPlanButton')));
      await tester.tap(find.byKey(const ValueKey('todayPlanButton')));
      await tester.pumpAndSettle();
      expect(spy.requests, hasLength(1));
      expect(spy.requests.single.avoidPlaceIds, isEmpty);
      await tester.ensureVisible(
        find.byKey(const ValueKey('todayReplanButton')),
      );
      await tester.tap(find.byKey(const ValueKey('todayReplanButton')));
      await tester.pumpAndSettle();
      expect(spy.requests, hasLength(2));
      expect(spy.requests.last.avoidPlaceIds, spy.results.first.placeIds);
      expect(
        spy.results.last.placeIds.toSet().intersection(
          spy.results.first.placeIds.toSet(),
        ),
        isEmpty,
      );
      expect(find.byKey(const ValueKey('todayResult')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a simulated location near Karnak shows the place pill, and the pill opens the location map',
    (tester) async {
      sim.set(const LatLng(25.7005, 32.64));
      await pump(tester, cityId: null);
      expect(find.byKey(const ValueKey('todayLocationPill')), findsOneWidget);
      expect(find.textContaining('Karnak Temple'), findsWidgets);
      expect(find.text('TODAY IN LUXOR'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('todayLocationPill')));
      await tester.pumpAndSettle();
      expect(visited, ['/snap/location']);
    },
  );

  testWidgets(
    'a location far from every city shows the city picker, never a failure',
    (tester) async {
      sim.set(const LatLng(27.5, 31.0));
      await pump(tester, cityId: null);
      expect(find.byKey(const ValueKey('todayCityPicker')), findsOneWidget);
      expect(find.byKey(const ValueKey('todayCity-luxor')), findsOneWidget);
      expect(find.byKey(const ValueKey('todayCity-cairo')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('todayCity-cairo')));
      await tester.pumpAndSettle();
      expect(find.text('TODAY IN CAIRO'), findsOneWidget);
      expect(find.byKey(const ValueKey('todayCityPicker')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a city with no candidates shows a friendly message with the city picker',
    (tester) async {
      await db.cities
          .doc('aswan')
          .set(
            const City(
              id: 'aswan',
              nameEn: 'Aswan',
              nameAr: 'أسوان',
              center: GeoPoint(24.09, 32.9),
            ),
          );
      await pump(tester, cityId: 'aswan');
      await tester.ensureVisible(find.byKey(const ValueKey('todayPlanButton')));
      await tester.tap(find.byKey(const ValueKey('todayPlanButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('todayEmpty')), findsOneWidget);
      expect(find.byKey(const ValueKey('todayCity-luxor')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
