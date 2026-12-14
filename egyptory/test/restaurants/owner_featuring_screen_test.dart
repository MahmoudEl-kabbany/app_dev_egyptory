import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/state/session_state.dart';
import 'package:egyptory/features/restaurants/data/restaurant_repository.dart';
import 'package:egyptory/features/restaurants/screens/owner_featuring_screen.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('active campaign shows stats and disables another request', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    final db = Db(firestore);
    final restaurants = RestaurantRepository(db);
    await restaurants.save(
      const Restaurant(
        id: 'nile-terrace',
        ownerId: 'owner',
        placeId: 'luxor-nile-terrace',
        cityId: 'luxor',
        name: 'Nile Terrace',
        nameAr: 'نايل تراس',
        location: GeoPoint(25.7, 32.6),
        openingHours: OpeningHours({
          'mon': [OpenWindow(720, 1380)],
        }),
      ),
    );
    await firestore.doc('restaurants/nile-terrace').update({
      'activeFeaturingRequestId': 'active',
      'featuredUntil': Timestamp.fromDate(
        DateTime.now().add(const Duration(days: 6)),
      ),
      'featuredSlots': ['lunch'],
      'plansThisWeek': 12,
      'pageTaps': 30,
      'ratingAvg': 4.5,
    });
    await db
        .featuringRequests('nile-terrace')
        .doc('active')
        .set(
          const FeaturingRequest(
            id: 'active',
            restaurantId: 'nile-terrace',
            ownerId: 'owner',
            periodDays: 7,
            slots: [MealSlot.lunch],
            status: FeaturingStatus.approved,
          ),
        );
    final session = SessionState(
      auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'owner')),
      db: db,
    );
    addTearDown(session.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SessionState>.value(value: session),
          Provider.value(value: db),
          Provider.value(value: restaurants),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: OwnerFeaturingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('12'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
    expect(find.text('4.5'), findsOneWidget);
    expect(find.textContaining('Campaign active'), findsOneWidget);
    expect(find.text('Live'), findsOneWidget);
    expect(find.text('Family trips'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    final action = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Request featuring'),
    );
    expect(action.onPressed, isNull);
    await firestore.doc('restaurants/nile-terrace').update({
      'activeFeaturingRequestId': null,
      'featuredUntil': null,
    });
    await firestore
        .doc('restaurants/nile-terrace/featuringRequests/active')
        .update({'status': 'rejected'});
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 1000));
    await tester.pumpAndSettle();
    expect(find.text('Request rejected'), findsOneWidget);
  });
}
