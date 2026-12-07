import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/features/passport/data/check_in_service.dart';
import 'package:egyptory/features/reviews/data/review_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('review retries retain one row and the original submitted content', () async {
    final db = Db(FakeFirebaseFirestore());
    final repository = ReviewRepository(db);
    const review = Review(
      id: 'attempt',
      targetType: ReviewTargetType.place,
      targetId: 'p',
      authorId: 'a',
      authorName: 'Alice',
      rating: 5,
      text: 'Good',
    );
    await repository.saveReview(review);
    await repository.saveReview(review);
    expect((await db.reviews.get()).size, 1);
    expect((await db.reviews.doc('attempt').get()).data()!.rating, 5);
  });
  test('only visible reviews for the selected nationality are returned', () async {
    final db = Db(FakeFirebaseFirestore());
    final repository = ReviewRepository(db);
    for (final entry in {'fr': 'FR', 'eg': 'EG', 'hidden': 'FR'}.entries) {
      await db.reviews
          .doc(entry.key)
          .set(
            Review(
              id: entry.key,
              targetType: ReviewTargetType.place,
              targetId: 'p',
              authorId: entry.key,
              authorName: entry.key,
              authorNationality: entry.value,
              rating: 4,
              text: entry.key,
              hidden: entry.key == 'hidden',
            ),
          );
    }
    final reviews = await repository.watchReviews(ReviewTargetType.place, 'p', nationality: 'FR').first;
    expect(reviews.map((r) => r.id), ['fr']);
  });
  test('verified visit queries isolate accounts and deduplicate city IDs', () async {
    final db = Db(FakeFirebaseFirestore());
    final service = FirestoreCheckInService(db);
    for (final id in ['p', 'q']) {
      await db.checkIns
          .doc('a_$id')
          .set(
            CheckIn(
              id: 'a_$id',
              uid: 'a',
              placeId: id,
              cityId: 'luxor',
              location: const GeoPoint(25, 32),
              verified: true,
            ),
          );
    }
    expect(await service.hasVerifiedVisit('a', placeId: 'p'), isTrue);
    expect(await service.hasVerifiedVisit('b', placeId: 'p'), isFalse);
    expect(await service.watchUnlockedCityIds('a').first, {'luxor'});
    expect(await service.watchVisitedPlaceIds('a').first, {'p', 'q'});
  });
}
