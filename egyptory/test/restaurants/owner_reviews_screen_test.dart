import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/state/session_state.dart';
import 'package:egyptory/features/restaurants/data/restaurant_repository.dart';
import 'package:egyptory/features/restaurants/screens/owner_reviews_screen.dart';
import 'package:egyptory/features/reviews/data/review_repository.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('owner Reviews shows visible restaurant reviews only', (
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
    await db.reviews
        .doc('visible')
        .set(
          const Review(
            id: 'visible',
            targetType: ReviewTargetType.restaurant,
            targetId: 'nile-terrace',
            authorId: 'guest',
            authorName: 'Visible Guest',
            rating: 5,
            text: 'Great view.',
          ),
        );
    await db.reviews
        .doc('hidden')
        .set(
          const Review(
            id: 'hidden',
            targetType: ReviewTargetType.restaurant,
            targetId: 'nile-terrace',
            authorId: 'guest2',
            authorName: 'Hidden Guest',
            rating: 1,
            text: 'Hidden text.',
            hidden: true,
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
          Provider.value(value: restaurants),
          Provider.value(value: ReviewRepository(db)),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: OwnerReviewsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Visible Guest'), findsOneWidget);
    expect(find.text('Great view.'), findsOneWidget);
    expect(find.text('Hidden Guest'), findsNothing);
    expect(find.text('Hidden text.'), findsNothing);
    expect(find.text('Write a review'), findsNothing);
  });
}
