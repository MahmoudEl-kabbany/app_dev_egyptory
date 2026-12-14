import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/router/routes.dart';
import 'package:egyptory/core/services/local_cache.dart';
import 'package:egyptory/core/state/session_state.dart';
import 'package:egyptory/core/theme/app_theme.dart';
import 'package:egyptory/core/widgets/widgets.dart';
import 'package:egyptory/features/explore/data/city_status.dart';
import 'package:egyptory/features/explore/data/egypt_paths.dart';
import 'package:egyptory/features/explore/data/featured_cities.dart';
import 'package:egyptory/features/explore/data/map_destinations.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/explore/screens/explore_home_screen.dart';
import 'package:egyptory/features/explore/widgets/city_art_poster.dart';
import 'package:egyptory/features/explore/widgets/egypt_map.dart';
import 'package:egyptory/features/explore/widgets/egypt_map_geometry.dart';
import 'package:egyptory/features/passport/data/check_in_service.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

/// CheckInService whose unlocked cities the test controls.
class _FakeCheckIns implements CheckInService {
  final unlocked = StreamController<Set<String>>.broadcast();

  @override
  Stream<Set<String>> watchUnlockedCityIds(String uid) => unlocked.stream;

  @override
  Future<bool> hasVerifiedVisit(String uid, {String? placeId, String? cityId}) async => false;

  @override
  Stream<Set<String>> watchVisitedPlaceIds(String uid) => const Stream.empty();

  @override
  Future<CheckIn> checkIn({
    required String uid,
    required Place place,
    required LatLng position,
    String? tripId,
    bool simulated = false,
    double radiusMeters = 250,
  }) =>
      throw UnimplementedError();
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('hit-testing', () {
    String? at(double lat, double lng) => EgyptMapGeometry.governorateAt(EgyptMapGeometry.project(lat, lng));

    test('picks the right governorate for known points', () {
      expect(at(30.0444, 31.2357), 'cairo');
      expect(at(25.6872, 32.6396), 'luxor');
      expect(at(24.0889, 32.8998), 'aswan');
      expect(at(31.2001, 29.9187), 'alexandria');
      expect(at(26.1551, 32.716), 'qena');
    });

    test('the sea is not a governorate', () {
      expect(at(33.0, 30.0), isNull); // Mediterranean
      expect(at(25.0, 37.5), isNull); // Red Sea
    });

    test('a pin wins over the governorate below it, and misses fall through', () {
      const cities = [
        City(id: 'cairo', nameEn: 'Cairo', nameAr: 'القاهرة', center: GeoPoint(30.0444, 31.2357)),
        City(id: 'giza', nameEn: 'Giza', nameAr: 'الجيزة', center: GeoPoint(30.0131, 31.2089)),
      ];
      final statuses = {'cairo': CityStatus.explored, 'giza': CityStatus.available};
      final markers = EgyptMapGeometry.markers(cities: cities, statuses: statuses);
      final giza = markers.firstWhere((m) => m.cityId == 'giza');
      // A few px off the Giza pin, but over the Cairo governorate: the pin wins.
      expect(EgyptMapGeometry.cityIdAt(giza.position + const Offset(3, 3), markers), 'giza');
      // Far from every pin: the governorate under the finger.
      expect(EgyptMapGeometry.cityIdAt(EgyptMapGeometry.project(25.6872, 32.6396), markers), 'luxor');
    });

    test('muted destinations are tappable and open their governorate', () {
      final markers = EgyptMapGeometry.markers(cities: const [], statuses: const {});
      expect(markers.length, mapDestinations.length);
      final siwa = markers.firstWhere((m) => m.label == 'Siwa');
      expect(EgyptMapGeometry.cityIdAt(siwa.position, markers), 'matrouh');
      final hurghada = markers.firstWhere((m) => m.label == 'Hurghada');
      expect(EgyptMapGeometry.cityIdAt(hurghada.position, markers), 'red-sea');
    });

    test('a destination turns into a bold city pin once its city is available', () {
      const port = City(id: 'port-said', nameEn: 'Port Said', nameAr: 'بورسعيد', center: GeoPoint(31.2653, 32.3019));
      final markers = EgyptMapGeometry.markers(cities: [port], statuses: {'port-said': CityStatus.available});
      expect(markers.where((m) => m.cityId == 'port-said').map((m) => m.status), [CityStatus.available]);
    });

    test('every governorate has a path and a zoom target inside the card', () {
      expect(egyptGovernorates.length, 27);
      for (final g in egyptGovernorates) {
        final (scale, t) = EgyptMapGeometry.zoomTarget(g.cityId, const Size(366, 352), 1);
        expect(scale, inInclusiveRange(2, 6), reason: g.cityId);
        expect(t.dx, lessThanOrEqualTo(0), reason: g.cityId);
        expect(t.dy, lessThanOrEqualTo(0), reason: g.cityId);
      }
    });
  });

  group('city status', () {
    test('explored, available and coming soon come from data only', () {
      final ids = ['cairo', 'giza', 'siwa'];
      final s = resolveCityStatuses(ids, explored: {'cairo'}, available: {'cairo', 'giza'});
      expect(s, {'cairo': CityStatus.explored, 'giza': CityStatus.available, 'siwa': CityStatus.comingSoon});
    });

    test('explored wins over available, and unknown ids are coming soon', () {
      expect(resolveCityStatus('x', explored: {'x'}, available: {}), CityStatus.explored);
      expect(resolveCityStatus('y', explored: {}, available: {}), CityStatus.comingSoon);
    });

    test('the explored count only counts cities on the map', () {
      expect(exploredCount(['a', 'b', 'c'], {'a', 'c', 'not-on-map'}), 2);
    });
  });

  group('featured posters', () {
    City city(String id, {bool featured = false, int order = 0}) =>
        City(id: id, nameEn: id, nameAr: id, center: const GeoPoint(0, 0), featured: featured, order: order);

    test('featuredCityIds: the featured cities and every city with places, Cairo, Giza, Luxor, Qena first', () {
      final featured = [city('cairo', featured: true), city('alexandria', featured: true, order: 2), city('luxor', featured: true, order: 3), city('aswan', featured: true, order: 4), city('giza', order: 1), city('qena', order: 24)];
      // As seeded today: places only in Cairo, Giza, Luxor and Qena.
      expect(featuredCityIds(const {'cairo': 11, 'giza': 3, 'luxor': 14, 'qena': 1}, featured), ['cairo', 'giza', 'luxor', 'qena', 'alexandria', 'aswan']);
      // Other cities with places follow the featured ones, the most places first.
      expect(
        featuredCityIds(const {'cairo': 1, 'fayoum': 2, 'siwa': 5, 'minya': 0}, featured),
        ['cairo', 'luxor', 'alexandria', 'aswan', 'siwa', 'fayoum'],
      );
      expect(featuredCityIds(const {}, const []), isEmpty);
    });
  });

  group('PlacesRepository.availableCityIds', () {
    test('lists cities that have a place, caches, and refreshes on demand', () async {
      final firestore = FakeFirebaseFirestore();
      final db = Db(firestore);
      final repo = PlacesRepository(db);
      Future<void> addPlace(String id, String cityId) => db.places.doc(id).set(
            Place(id: id, cityId: cityId, nameEn: id, nameAr: id, location: const GeoPoint(0, 0)),
          );
      await addPlace('a', 'cairo');
      await addPlace('b', 'cairo');
      await addPlace('c', 'luxor');
      expect(await repo.availableCityIds(), {'cairo', 'luxor'});

      await addPlace('d', 'aswan');
      expect(await repo.availableCityIds(), {'cairo', 'luxor'}, reason: 'cached');
      expect(await repo.availableCityIds(refresh: true), {'cairo', 'luxor', 'aswan'});
      expect(await repo.placeCountsByCity(), {'cairo': 2, 'luxor': 1, 'aswan': 1}, reason: 'the same cached read');
    });
  });

  group('Explore home screen', () {
    late FakeFirebaseFirestore firestore;
    late Db db;
    late _FakeCheckIns checkIns;
    late MemoryLocalCache cache;
    late List<String> visited;

    setUp(() async {
      firestore = FakeFirebaseFirestore();
      db = Db(firestore);
      checkIns = _FakeCheckIns();
      cache = MemoryLocalCache();
      visited = [];
      Future<void> city(String id, String en, String ar, double lat, double lng, {bool featured = false, int order = 0}) =>
          db.cities.doc(id).set(City(id: id, nameEn: en, nameAr: ar, center: GeoPoint(lat, lng), featured: featured, order: order));
      await city('cairo', 'Cairo', 'القاهرة', 30.0444, 31.2357, featured: true);
      await city('luxor', 'Luxor', 'الأقصر', 25.6872, 32.6396, featured: true, order: 1);
      await city('matrouh', 'Matrouh', 'مطروح', 31.3543, 27.2373, order: 2);
      for (final p in [('p1', 'cairo'), ('p2', 'luxor')]) {
        await db.places.doc(p.$1).set(Place(id: p.$1, cityId: p.$2, nameEn: p.$1, nameAr: p.$1, location: const GeoPoint(0, 0)));
      }
    });

    tearDown(() => checkIns.unlocked.close());

    Future<void> open(WidgetTester tester, {double width = 390, double textScale = 1}) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // Created inside the test body so its microtasks run on the test clock.
      await checkIns.unlocked.close();
      checkIns = _FakeCheckIns();
      final auth = MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u1', email: 'a@b.c'));
      final session = SessionState(auth: auth, db: db);
      addTearDown(session.dispose);
      final router = GoRouter(
        initialLocation: AppRoutes.explore,
        routes: [
          GoRoute(path: AppRoutes.explore, builder: (_, _) => const ExploreHomeScreen()),
          GoRoute(
            path: '/explore/city/:cityId',
            builder: (_, s) {
              visited.add(s.uri.toString());
              return Scaffold(body: Text('hub ${s.pathParameters['cityId']}'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider<SessionState>.value(value: session),
          Provider<PlacesRepository>.value(value: PlacesRepository(db)),
          Provider<CheckInService>.value(value: checkIns),
          Provider<LocalCache>.value(value: cache),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      ));
      // Let the mock auth and the fake Firestore deliver (the session loads async).
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('the Explore header follows changes to the signed-in profile photo', (tester) async {
      const url = 'https://example.test/explore-avatar.png';
      await db.raw.doc('users/u1').set({'displayName': 'Mahmoud', 'role': 'traveler'});
      await open(tester);
      expect(find.text('M'), findsOneWidget);

      await db.user('u1').update({'photoUrl': url});
      await tester.pump();
      await tester.pump();
      final picture = find.byWidgetPredicate((widget) => widget is Image && widget.image == const NetworkImage(url));
      expect(picture, findsOneWidget);

      await db.user('u1').update({'photoUrl': null});
      await tester.pump();
      await tester.pump();
      expect(picture, findsNothing);
    });

    /// Tap on the map at the artboard position of [lat],[lng].
    Future<void> tapMap(WidgetTester tester, double lat, double lng) async {
      final box = tester.getRect(find.byType(EgyptMap));
      final f = box.width / egyptMapWidth;
      await tester.tapAt(box.topLeft + EgyptMapGeometry.project(lat, lng) * f);
      await tester.pump(); // tap
      await tester.pump(const Duration(milliseconds: 450)); // zoom (400 ms)
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('shows the wireframe content and "0 of 27 explored"', (tester) async {
      await open(tester);
      expect(find.text('WHERE IN EGYPT NEXT?'), findsOneWidget);
      expect(find.text('EGYPTORY'), findsOneWidget);
      expect(find.text('Tap to zoom in'), findsOneWidget);
      expect(find.text('0 of 27 explored'), findsOneWidget);
      expect(find.text('Explored'), findsOneWidget);
      expect(find.text('Available'), findsOneWidget);
      expect(find.text('Coming soon'), findsOneWidget);
      expect(find.text('Featured posters'), findsOneWidget);
      expect(find.text('CAIRO'), findsOneWidget);
      expect(find.text('LUXOR'), findsOneWidget);
    });

    testWidgets('the posters strip is data-driven: every city with places, Cairo, Giza, Luxor, Qena first', (tester) async {
      // Giza and Qena are NOT featured in their city docs (as in seed/cities.json): they still get a poster.
      await db.cities.doc('giza').set(const City(id: 'giza', nameEn: 'Giza', nameAr: 'الجيزة', center: GeoPoint(30.01, 31.21), order: 1));
      await db.cities.doc('qena').set(const City(id: 'qena', nameEn: 'Qena', nameAr: 'قنا', center: GeoPoint(26.16, 32.72), order: 24));
      final extra = [('g1', 'giza'), ('g2', 'giza'), ('q1', 'qena'), ('a1', 'aswan'), ('a2', 'aswan'), ('a3', 'aswan'), ('x1', 'alexandria')];
      for (final p in extra) {
        await db.places.doc(p.$1).set(Place(id: p.$1, cityId: p.$2, nameEn: p.$1, nameAr: p.$1, location: const GeoPoint(0, 0)));
      }
      await open(tester);
      // Wide enough for the whole strip (the list only builds what is on screen).
      tester.view.physicalSize = const Size(1000, 1800);
      await tester.pumpAndSettle();

      final ids = ['cairo', 'giza', 'luxor', 'qena', 'aswan', 'alexandria'];
      for (final id in ids) {
        expect(find.byKey(ValueKey('poster-$id')), findsOneWidget, reason: id);
      }
      // Matrouh has a city doc but no places and is not featured: no poster (it stays on the map).
      expect(find.byKey(const ValueKey('poster-matrouh')), findsNothing);
      final xs = [for (final id in ids) tester.getTopLeft(find.byKey(ValueKey('poster-$id'))).dx];
      expect(xs, [...xs]..sort(), reason: 'Cairo, Giza, Luxor, Qena, then Aswan (3 places) before Alexandria (1)');

      final giza = tester.widget<CityArtPoster>(find.byKey(const ValueKey('poster-giza')));
      expect(giza.name, 'Giza');
      expect(giza.nameAr, 'الجيزة');
      expect(giza.look.landmark, 'giza-pyramids');
      expect(giza.countLabel, '2 places');
      final qena = tester.widget<CityArtPoster>(find.byKey(const ValueKey('poster-qena')));
      expect(qena.look.landmark, 'qena-dendera-temple');
      expect(qena.countLabel, '1 place');
      // Aswan has no city doc here: the name comes from the governorate list.
      expect(tester.widget<CityArtPoster>(find.byKey(const ValueKey('poster-aswan'))).name, 'Aswan');
      expect(tester.widget<CityArtPoster>(find.byKey(const ValueKey('poster-aswan'))).look.art, PosterArtStyle.nile);
      // Cairo and Luxor keep their original posters.
      expect(tester.widget<CityArtPoster>(find.byKey(const ValueKey('poster-cairo'))).look.art, PosterArtStyle.pyramids);
      expect(tester.widget<CityArtPoster>(find.byKey(const ValueKey('poster-luxor'))).look.art, PosterArtStyle.temple);
    });

    testWidgets('a featured city with no places keeps its poster, with no count', (tester) async {
      await db.cities.doc('alexandria').set(const City(id: 'alexandria', nameEn: 'Alexandria', nameAr: 'الإسكندرية', center: GeoPoint(31.2, 29.92), featured: true, order: 2));
      await open(tester);
      tester.view.physicalSize = const Size(1000, 1800);
      await tester.pumpAndSettle();
      final alex = tester.widget<CityArtPoster>(find.byKey(const ValueKey('poster-alexandria')));
      expect(alex.look.art, PosterArtStyle.citadel);
      expect(alex.countLabel, isNull);
    });

    testWidgets('tapping the Qena poster opens the Qena hub', (tester) async {
      await db.cities.doc('qena').set(const City(id: 'qena', nameEn: 'Qena', nameAr: 'قنا', center: GeoPoint(26.16, 32.72), order: 24));
      await db.places.doc('q1').set(const Place(id: 'q1', cityId: 'qena', nameEn: 'q1', nameAr: 'q1', location: GeoPoint(0, 0)));
      await open(tester);
      await tester.dragUntilVisible(find.byKey(const ValueKey('poster-qena')), find.byType(ListView), const Offset(-200, 0));
      await tester.tap(find.byKey(const ValueKey('poster-qena')));
      await tester.pumpAndSettle();
      expect(visited, ['/explore/city/qena']);
    });

    testWidgets('does not overflow on a 360 px phone at 1.3x text', (tester) async {
      await open(tester, width: 360, textScale: 1.3);
      expect(tester.takeException(), isNull);
      expect(find.text('0 of 27 explored'), findsOneWidget);
    });

    testWidgets('the explored count follows the unlocked-cities stream', (tester) async {
      await open(tester);
      checkIns.unlocked.add({'cairo'});
      await tester.pump();
      await tester.pump();
      expect(find.text('1 of 27 explored'), findsOneWidget);
      checkIns.unlocked.add({'cairo', 'luxor', 'aswan'});
      await tester.pump();
      await tester.pump();
      expect(find.text('3 of 27 explored'), findsOneWidget);
      checkIns.unlocked.add({});
      await tester.pump();
      await tester.pump();
      expect(find.text('0 of 27 explored'), findsOneWidget);
    });

    testWidgets('tapping a city pin zooms in, then opens its hub; the chip is gone for good', (tester) async {
      await open(tester);
      await tapMap(tester, 25.6872, 32.6396); // Luxor pin
      expect(visited, ['/explore/city/luxor']);
      expect(find.text('hub luxor'), findsOneWidget);
      expect(cache.get<bool>(LocalCache.settingsBox, ExploreHomeScreen.zoomHintSeenKey), isTrue);
    });

    testWidgets('the zoom hint stays hidden on the next visit', (tester) async {
      await cache.put(LocalCache.settingsBox, ExploreHomeScreen.zoomHintSeenKey, true);
      await open(tester);
      expect(find.text('Tap to zoom in'), findsNothing);
    });

    testWidgets('an available governorate without a pin tap opens its hub', (tester) async {
      await open(tester);
      // Inland Luxor governorate, away from the pin.
      final p = EgyptMapGeometry.project(25.6872, 32.6396);
      expect(EgyptMapGeometry.governorateAt(p), 'luxor');
      await tapMap(tester, 25.6872, 32.6396);
      expect(visited.last, '/explore/city/luxor');
    });

    testWidgets('a coming-soon governorate zooms in and shows the Coming soon sheet', (tester) async {
      await open(tester);
      await tapMap(tester, 29.202, 25.521); // Siwa dot, inside Matrouh
      expect(visited, isEmpty);
      expect(find.text('MATROUH IS COMING SOON'), findsOneWidget);
      expect(find.text('Got it'), findsOneWidget);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(find.text('Got it'), findsNothing);
    });

    testWidgets('tapping the sea does nothing', (tester) async {
      await open(tester);
      await tapMap(tester, 33.0, 30.0);
      expect(visited, isEmpty);
      expect(find.text('Tap to zoom in'), findsOneWidget);
    });
  });
}
