import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/state/session_state.dart';
import 'package:egyptory/core/widgets/widgets.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/trips/screens/create_trip_screen.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Future<void> _pumpCreateTrip(
  WidgetTester tester, {
  required bool premium,
}) async {
  final firestore = FakeFirebaseFirestore();
  await firestore.doc('cities/luxor').set({
    'nameEn': 'Luxor',
    'nameAr': 'الأقصر',
    'center': const GeoPoint(25.7, 32.6),
    'order': 0,
  });
  await firestore.doc('users/owner').set({
    'displayName': 'Owner',
    'role': 'traveler',
    'isPremium': premium,
  });
  final db = Db(firestore);
  final session = SessionState(
    auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'owner')),
    db: db,
  );
  addTearDown(session.dispose);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SessionState>.value(value: session),
        Provider.value(value: PlacesRepository(db)),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: CreateTripScreen(cityId: 'luxor'),
      ),
    ),
  );
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('family trip audience can be selected independently', (
    tester,
  ) async {
    await _pumpCreateTrip(tester, premium: false);

    Finder familyChip() => find.ancestor(
      of: find.text('Family trip'),
      matching: find.byType(TagChip),
    );

    expect(tester.widget<TagChip>(familyChip()).selected, isFalse);
    expect(find.byType(Switch), findsNothing);
    await tester.tap(find.text('Family trip'));
    await tester.pumpAndSettle();
    expect(tester.widget<TagChip>(familyChip()).selected, isTrue);
  });

  testWidgets('premium alone reveals the no-featured option', (tester) async {
    await _pumpCreateTrip(tester, premium: true);

    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    expect(find.byType(Switch), findsOneWidget);
    expect(
      find.text(
        'Premium: no featured places, stops are chosen by rating and fit only',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TagChip>(
            find.ancestor(
              of: find.text('Family trip'),
              matching: find.byType(TagChip),
            ),
          )
          .selected,
      isFalse,
    );
  });
}
