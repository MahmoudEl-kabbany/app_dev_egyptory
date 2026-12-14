import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/state/session_state.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/restaurants/data/restaurant_repository.dart';
import 'package:egyptory/features/restaurants/screens/owner_listing_screen.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Future<SessionState> _session(Db db) async {
  final session = SessionState(
    auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'owner')),
    db: db,
  );
  return session;
}

Future<void> _pumpOwner(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets(
    'empty owner can start a listing and receives inline required-field errors',
    (tester) async {
      final firestore = FakeFirebaseFirestore();
      final db = Db(firestore);
      final repository = RestaurantRepository(db);
      await db.raw.doc('cities/luxor').set({
        'nameEn': 'Luxor',
        'nameAr': 'الأقصر',
        'center': const GeoPoint(25.7, 32.6),
        'order': 0,
      });
      final session = await _session(db);
      addTearDown(session.dispose);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<SessionState>.value(value: session),
            Provider.value(value: db),
            Provider.value(value: repository),
            Provider.value(value: PlacesRepository(db)),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: OwnerListingScreen(),
          ),
        ),
      );
      await _pumpOwner(tester);
      expect(find.text('Add restaurant'), findsOneWidget);

      await tester.tap(find.text('Add restaurant'));
      await _pumpOwner(tester);
      await tester.tap(find.text('Save'));
      await _pumpOwner(tester);
      expect(find.text('Enter a restaurant name.'), findsNWidgets(2));

      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('owner-name-en')),
          matching: find.byType(TextFormField),
        ),
        'Nile Cafe',
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('owner-name-ar')),
          matching: find.byType(TextFormField),
        ),
        'مقهى النيل',
      );
      await tester.tap(find.text('Save'));
      await _pumpOwner(tester);
      expect((await firestore.collection('restaurants').get()).docs, isEmpty);
    },
  );

  testWidgets('editing a listing preserves server-owned analytics', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    final db = Db(firestore);
    final repository = RestaurantRepository(db);
    await repository.save(
      const Restaurant(
        id: 'nile-terrace',
        ownerId: 'owner',
        placeId: 'luxor-nile-terrace',
        cityId: 'luxor',
        name: 'Nile Terrace',
        nameAr: 'نايل تراس',
        location: GeoPoint(25.7005, 32.6378),
        openingHours: OpeningHours({
          'mon': [OpenWindow(720, 1380)],
        }),
      ),
    );
    await firestore.doc('restaurants/nile-terrace').update({
      'plansThisWeek': 11,
      'pageTaps': 22,
      'ratingAvg': 4.7,
    });
    await db.raw.doc('cities/luxor').set({
      'nameEn': 'Luxor',
      'nameAr': 'الأقصر',
      'center': const GeoPoint(25.7, 32.6),
      'order': 0,
    });
    final session = await _session(db);
    addTearDown(session.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SessionState>.value(value: session),
          Provider.value(value: db),
          Provider.value(value: repository),
          Provider.value(value: PlacesRepository(db)),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: OwnerListingScreen(),
        ),
      ),
    );
    await _pumpOwner(tester);
    expect(find.text('Save'), findsNothing);
    await tester.tap(find.text('Edit listing'));
    await _pumpOwner(tester);
    final nameField = find.descendant(
      of: find.byKey(const ValueKey('owner-name-en')),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(nameField, 'Nile Terrace Updated');
    await tester.tap(find.text('Save'));
    await _pumpOwner(tester);

    final saved = (await firestore.doc('restaurants/nile-terrace').get())
        .data()!;
    expect(saved['nameEn'], 'Nile Terrace Updated');
    expect(saved['placeId'], 'luxor-nile-terrace');
    expect(saved['plansThisWeek'], 11);
    expect(saved['pageTaps'], 22);
    expect(saved['ratingAvg'], 4.7);
    expect(find.text('Edit listing'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
    expect(find.text('Nile Terrace Updated'), findsOneWidget);

    await repository.save(
      const Restaurant(
        id: 'another',
        ownerId: 'owner',
        placeId: 'restaurant-another',
        cityId: 'luxor',
        name: 'Another Cafe',
        nameAr: 'مقهى',
        location: GeoPoint(25.7, 32.6),
        openingHours: OpeningHours({
          'mon': [OpenWindow(720, 1380)],
        }),
      ),
    );
    await _pumpOwner(tester);
    await tester.tap(find.text('Add restaurant'));
    await _pumpOwner(tester);
    expect(find.text('Save'), findsOneWidget);
    expect(tester.widget<TextFormField>(nameField).controller!.text, isEmpty);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Cancel'));
    await _pumpOwner(tester);
    expect(find.text('Edit listing'), findsOneWidget);
    expect(
      (await firestore.collection('restaurants').get()).docs,
      hasLength(2),
    );
  });

  testWidgets('the map pin can be dragged to select a restaurant location', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    final db = Db(firestore);
    final repository = RestaurantRepository(db);
    await db.raw.doc('cities/luxor').set({
      'nameEn': 'Luxor',
      'nameAr': 'الأقصر',
      'center': const GeoPoint(25.7, 32.6),
      'order': 0,
    });
    final session = await _session(db);
    addTearDown(session.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SessionState>.value(value: session),
          Provider.value(value: db),
          Provider.value(value: repository),
          Provider.value(value: PlacesRepository(db)),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: OwnerListingScreen(),
        ),
      ),
    );
    await _pumpOwner(tester);
    await tester.tap(find.text('Add restaurant'));
    await _pumpOwner(tester);
    final locationPicker = find.byKey(const ValueKey('owner-location-picker'));
    await tester.scrollUntilVisible(
      locationPicker,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(locationPicker);
    await tester.pumpAndSettle();

    expect(find.text('Use this location'), findsOneWidget);
    final pin = find.byKey(const ValueKey('owner-location-pin'));
    expect(pin, findsOneWidget);
    await tester.drag(pin, const Offset(80, 30));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use this location'));
    await tester.pumpAndSettle();

    expect(find.text('Choose location on map'), findsNothing);
    expect(find.text('25.70000, 32.60000'), findsNothing);
  });
}
