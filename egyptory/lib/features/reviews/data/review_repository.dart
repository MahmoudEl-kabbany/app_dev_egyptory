import 'package:cloud_functions/cloud_functions.dart';

import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';

/// OWNER: Mahmoud Magdy. Reviews (places, restaurants, cities, trip mates)
/// and local tips.
///
/// Rules enforce "a review can only be posted after a check-in or a completed
/// trip in that city". Check `CheckInService.hasVerifiedVisit` in the UI
/// too, so you can show a friendly message instead of a permission error.
class ReviewRepository {
  ReviewRepository(this._db);

  final Db _db;

  /// Reviews for a target, newest first. Pass [nationality] to filter
  /// (Fig. 10: All / French / Egyptian / ...).
  Stream<List<Review>> watchReviews(ReviewTargetType type, String targetId, {String? nationality}) {
    var q = _db.reviews
        .where('targetType', isEqualTo: type.name)
        .where('targetId', isEqualTo: targetId)
        .where('hidden', isEqualTo: false);
    if (nationality != null) {
      q = q.where('authorNationality', isEqualTo: nationality);
    }
    return q.orderBy('createdAt', descending: true).snapshots().map((s) => s.docs.map((d) => d.data()).toList());
  }

  Future<void> addReview(Review review) => _db.reviews.add(review);

  Stream<List<Tip>> watchTips(String placeId) => _db.tips
      .where('placeId', isEqualTo: placeId)
      .where('hidden', isEqualTo: false)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => d.data()).toList());

  Future<void> addTip(Tip tip) => _db.tips.add(tip);

  Future<void> saveReview(Review review) async {
    final ref = _db.reviews.doc(review.id);
    await _db.raw.runTransaction((tx) async {
      final existing = await tx.get(ref);
      if (!existing.exists) tx.set(ref, review);
    });
  }

  Future<void> saveTip(Tip tip) async {
    final ref = _db.tips.doc(tip.id);
    await _db.raw.runTransaction((tx) async {
      final existing = await tx.get(ref);
      if (!existing.exists) tx.set(ref, tip);
    });
  }

  Stream<List<Review>> watchFeedback(String uid, String tripId) => _db.reviews
      .where('authorId', isEqualTo: uid)
      .where('tripId', isEqualTo: tripId)
      .snapshots()
      .map((s) => s.docs.map((d) => d.data()).toList());
  Future<void> submitFeedback({
    required String tripId,
    required ReviewTargetType type,
    required String targetId,
    required int rating,
    String text = '',
    String? stopId,
  }) async {
    await FirebaseFunctions.instanceFor(region: 'europe-west1').httpsCallable('submitTripFeedback').call({
      'tripId': tripId,
      'targetType': type.name,
      'targetId': targetId,
      'rating': rating,
      'text': text,
      'stopId': stopId,
    });
  }
}
