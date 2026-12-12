import '../../../core/models/models.dart';

/// CONTRACT, provided by Rana Ali (review summaries by nationality, 4E).
/// Consumed by Mahmoud Magdy's PlaceReviewsTab when a nationality filter is
/// on: "What French travelers say".
///
/// Built ONLY from the reviews shown. Cached in
/// `reviewSummaries/{placeId_nationality_lang}` and regenerated when the
/// review count changes.
abstract class ReviewSummaryService {
  /// Returns a 2-3 sentence summary, or null if there are too few reviews.
  Future<String?> summarize({
    required String placeId,
    required String nationality,
    required String lang,
    required List<Review> reviews,
  });
}

/// STUB: no summary. The app uses GeminiReviewSummaryService unless
/// `--dart-define=STUB_REVIEW_SUMMARY=true`.
class StubReviewSummaryService implements ReviewSummaryService {
  @override
  Future<String?> summarize({
    required String placeId,
    required String nationality,
    required String lang,
    required List<Review> reviews,
  }) async =>
      null;
}
