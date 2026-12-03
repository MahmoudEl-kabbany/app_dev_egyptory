import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/review_repository.dart';

/// CONTRACT, provided by Mahmoud Magdy.
/// Consumed by Rana's place screen (Fig. 10, "Reviews" tab).
///
/// STARTER version: plain list of reviews. TODO(magdy): nationality filter
/// chips, the AI summary card at the top (call Rana's ReviewSummaryService
/// with the filtered reviews), report button.
class PlaceReviewsTab extends StatelessWidget {
  const PlaceReviewsTab({super.key, required this.placeId, this.targetType = ReviewTargetType.place});

  final String placeId;
  final ReviewTargetType targetType;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Review>>(
      stream: context.read<ReviewRepository>().watchReviews(targetType, placeId),
      builder: (context, snap) => asyncView(snap, (reviews) {
        if (reviews.isEmpty) return const EmptyState(icon: Icons.rate_review_outlined);
        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: reviews.length,
          separatorBuilder: (_, _) => const Divider(),
          itemBuilder: (_, i) {
            final r = reviews[i];
            return ListTile(
              title: Text(r.authorName),
              subtitle: Text(r.text),
              trailing: RatingStars(rating: r.rating.toDouble(), size: 14),
            );
          },
        );
      }),
    );
  }
}
