import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/services/local_cache.dart';
import 'package:egyptory/core/state/session_state.dart';
import 'package:egyptory/core/widgets/widgets.dart';
import 'package:egyptory/features/album/data/photo_repository.dart';
import 'package:egyptory/features/album/logic/album_filter.dart';
import 'package:egyptory/features/album/screens/album_screen.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/passport/logic/city_album.dart';
import 'package:egyptory/features/passport/passport_routes.dart';
import 'package:egyptory/features/passport/widgets/passport_widgets.dart';
import 'package:egyptory/features/safety/data/safety_repository.dart';
import 'package:egyptory/features/trips/data/trip_repository.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

TripPhoto photo(String id, String owner, PhotoVisibility v, {String? placeId = 'luxor-karnak', bool hidden = false}) =>
    TripPhoto(
      id: id,
      ownerId: owner,
      tripId: 't',
      placeId: placeId,
      storagePath: 'p/$id',
      visibility: v,
      tripMemberIds: const ['a', 'b'],
      hidden: hidden,
      caption: id,
    );

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('city album logic', () {
    final shared = [
      photo('g1', 'b', PhotoVisibility.group),
      photo('e1', 'a', PhotoVisibility.everyone),
      photo('far', 'b', PhotoVisibility.group, placeId: 'cairo-khan'),
      photo('untagged', 'b', PhotoVisibility.group, placeId: null),
    ];
    final mine = [
      photo('e1', 'a', PhotoVisibility.everyone),
      photo('m1', 'a', PhotoVisibility.onlyMe),
      photo('m2', 'a', PhotoVisibility.onlyMe, placeId: 'cairo-khan'),
    ];
    List<String> ids(AlbumTab t) => [
      for (final p in cityAlbumPhotos(t, cityPlaceIds: {'luxor-karnak'}, shared: shared, mine: mine)) p.id,
    ]..sort();

    test('All is mine plus shared, once each, only for places in the city', () {
      expect(ids(AlbumTab.all), ['e1', 'g1', 'm1']);
    });
    test('Group is what is shared; Only me is my private photos in the city', () {
      expect(ids(AlbumTab.group), ['e1', 'g1']);
      expect(ids(AlbumTab.onlyMe), ['m1']);
    });
    test('a photo with no place, or a place in another city, is left out', () {
      expect(ids(AlbumTab.all), isNot(contains('untagged')));
      expect(ids(AlbumTab.all), isNot(contains('far')));
    });
    test('travelers counts distinct photographers', () {
      expect(travelerCount([photo('1', 'a', PhotoVisibility.group), photo('2', 'a', PhotoVisibility.group)]), 1);
      expect(travelerCount([photo('1', 'a', PhotoVisibility.group), photo('2', 'b', PhotoVisibility.group)]), 2);
      expect(travelerCount(const []), 0);
    });
  });

  group('Passport screen and city album', () {
    late Db db;
    late SessionState session;

    setUp(() async {
      db = Db(FakeFirebaseFirestore());
      await db.user('a').set(const AppUser(uid: 'a', displayName: 'Emily', nationality: 'US'));
      await db.user('b').set(const AppUser(uid: 'b', displayName: 'Salma', nationality: 'EG'));
      session = SessionState(
        auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'a')),
        db: db,
      );
      Future<void> city(String id, String en, String ar) =>
          db.cities.doc(id).set(City(id: id, nameEn: en, nameAr: ar, center: const GeoPoint(26, 32)));
      await city('cairo', 'Cairo', 'القاهرة');
      await city('giza', 'Giza', 'الجيزة');
      await city('luxor', 'Luxor', 'الأقصر');
      await db.places
          .doc('luxor-karnak')
          .set(const Place(id: 'luxor-karnak', cityId: 'luxor', nameEn: 'Karnak', nameAr: 'الكرنك', location: GeoPoint(25.7, 32.6)));
      await db.places
          .doc('cairo-khan')
          .set(const Place(id: 'cairo-khan', cityId: 'cairo', nameEn: 'Khan', nameAr: 'الخان', location: GeoPoint(30, 31)));
    });
    tearDown(() => session.dispose());

    Future<void> checkIn(String city, DateTime when) => db.checkIns
        .doc('a_$city')
        .set(CheckIn(id: 'a_$city', uid: 'a', placeId: '$city-p', cityId: city, location: const GeoPoint(25, 32), verified: true, createdAt: when));

    Future<void> open(WidgetTester tester, {String location = '/passport'}) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(initialLocation: location, routes: [passportRoute]);
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider.value(value: db),
            ChangeNotifierProvider.value(value: session),
            Provider<LocalCache>.value(value: MemoryLocalCache()),
            Provider.value(value: PlacesRepository(db)),
            Provider.value(value: TripRepository(db)),
            Provider.value(value: PhotoRepository(db, () => throw StateError('no storage in this test'))),
            Provider.value(value: SafetyRepository(db)),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();
    }

    testWidgets('empty passport: heading, 0 of 27, map chip, prompt and locked tiles, no stamp', (tester) async {
      await open(tester);
      expect(find.text('YOUR EGYPT'), findsOneWidget);
      expect(find.text('0 of 27'), findsOneWidget);
      expect(find.text('Gold = explored'), findsOneWidget);
      expect(find.text('Check in to unlock your first city.'), findsOneWidget);
      expect(find.byType(StampCard), findsNothing);
      expect(find.byType(PassportThumb), findsNothing);
      expect(find.byType(LockedThumb), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('three unlocked cities: 3 of 27, the latest stamp, a thumbnail each and two locked tiles', (tester) async {
      await checkIn('cairo', DateTime(2026, 10, 2));
      await checkIn('giza', DateTime(2026, 10, 3));
      await checkIn('luxor', DateTime(2026, 11, 14));
      await open(tester);
      expect(find.text('3 of 27'), findsOneWidget);
      expect(tester.widget<AppProgressBar>(find.byType(AppProgressBar)).value, closeTo(3 / 27, 0.001));
      expect(find.text('LUXOR UNLOCKED'), findsOneWidget);
      expect(find.text('VISITED 14 NOV'), findsOneWidget);
      expect(find.byType(StampCard), findsOneWidget);
      expect(find.byType(PassportThumb), findsNWidgets(3));
      expect(find.byType(LockedThumb), findsNWidgets(2));
      expect(find.text('Check in to unlock your first city.'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tapping a city thumbnail opens its Egyptures album with the tabs', (tester) async {
      await checkIn('luxor', DateTime(2026, 11, 14));
      await db.photos.doc('g1').set(photo('g1', 'b', PhotoVisibility.group));
      await db.photos.doc('e1').set(photo('e1', 'a', PhotoVisibility.everyone));
      await db.photos.doc('m1').set(photo('m1', 'a', PhotoVisibility.onlyMe));
      await db.photos.doc('far').set(photo('far', 'a', PhotoVisibility.group, placeId: 'cairo-khan'));
      await db.photos.doc('gone').set(photo('gone', 'b', PhotoVisibility.group, hidden: true));
      await open(tester);

      await tester.tap(find.byKey(const ValueKey('album-luxor')));
      await tester.pumpAndSettle();
      expect(find.text('LUXOR EGYPTURES'), findsOneWidget);
      expect(find.textContaining('3 photos'), findsOneWidget);
      expect(find.textContaining('2 travelers'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Group'), findsOneWidget);
      expect(find.text('Only me'), findsWidgets);
      expect(find.byType(AlbumLegend), findsOneWidget);

      int tiles() => tester.widgetList(find.byType(AlbumPhotoTile)).length;
      expect(tiles(), 3, reason: 'All: g1, e1, m1; far (another city) and gone (hidden) are left out');
      await tester.tap(find.text('Group'));
      await tester.pumpAndSettle();
      expect(tiles(), 2, reason: 'Group: g1 and e1');
      await tester.tap(find.text('Only me').first);
      await tester.pumpAndSettle();
      expect(tiles(), 1, reason: 'Only me: m1');
      expect(tester.takeException(), isNull);
    });

    testWidgets('a city with no photos shows the empty state', (tester) async {
      await checkIn('luxor', DateTime(2026, 11, 14));
      await open(tester, location: passportAlbumPath('luxor'));
      expect(find.text('LUXOR EGYPTURES'), findsOneWidget);
      expect(find.text('No photos yet. Add the first one!'), findsOneWidget);
      expect(find.textContaining('0 photos'), findsOneWidget);
    });
  });
}
