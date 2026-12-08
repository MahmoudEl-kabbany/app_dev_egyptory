import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../reviews/data/review_repository.dart';
import '../data/restaurant_repository.dart';
import '../widgets/owner_header.dart';
import '../widgets/owner_tab_strip.dart';

class OwnerReviewsScreen extends StatefulWidget {
  const OwnerReviewsScreen({super.key});

  @override
  State<OwnerReviewsScreen> createState() => _OwnerReviewsScreenState();
}

class _OwnerReviewsScreenState extends State<OwnerReviewsScreen> {
  String? _restaurantId;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          OwnerHeader(title: context.l10n.owner_reviewsTitle),
          const OwnerTabStrip(selected: 2),
          Expanded(
            child: StreamBuilder<List<Restaurant>>(
              stream: context.read<RestaurantRepository>().watchOwnedBy(
                context.watch<SessionState>().uid ?? '',
              ),
              builder: (context, snapshot) {
                if (snapshot.hasError) return ErrorView(error: snapshot.error);
                if (!snapshot.hasData) return const LoadingView();
                final restaurants = snapshot.data!;
                if (restaurants.isEmpty) {
                  return EmptyState(
                    message: context.l10n.owner_listingNoRestaurants,
                    icon: Icons.storefront_outlined,
                  );
                }
                final selected =
                    restaurants
                        .where((restaurant) => restaurant.id == _restaurantId)
                        .firstOrNull ??
                    restaurants.first;
                _restaurantId = selected.id;
                return Column(
                  children: [
                    if (restaurants.length > 1)
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: DropdownButtonFormField<String>(
                          key: ValueKey(selected.id),
                          initialValue: selected.id,
                          decoration: InputDecoration(
                            labelText: context.l10n.owner_listingSelect,
                          ),
                          items: [
                            for (final restaurant in restaurants)
                              DropdownMenuItem(
                                value: restaurant.id,
                                child: Text(restaurant.nameEn),
                              ),
                          ],
                          onChanged: (id) => setState(() => _restaurantId = id),
                        ),
                      ),
                    Expanded(
                      child: StreamBuilder<List<Review>>(
                        stream: context.read<ReviewRepository>().watchReviews(
                          ReviewTargetType.restaurant,
                          selected.id,
                        ),
                        builder: (context, reviewsSnapshot) {
                          if (reviewsSnapshot.hasError) {
                            return ErrorView(error: reviewsSnapshot.error);
                          }
                          if (!reviewsSnapshot.hasData) {
                            return const LoadingView();
                          }
                          final reviews = reviewsSnapshot.data!;
                          if (reviews.isEmpty) {
                            return EmptyState(
                              message: context.l10n.owner_reviewsEmpty,
                              icon: Icons.rate_review_outlined,
                            );
                          }
                          return ListView.separated(
                            padding: const EdgeInsets.all(AppSpacing.screen),
                            itemCount: reviews.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) =>
                                _ReviewCard(review: reviews[index]),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                review.authorName,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            RatingStars(rating: review.rating.toDouble(), size: 16),
          ],
        ),
        if (review.text.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(review.text),
        ],
      ],
    ),
  );
}
