import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../reviews/data/review_repository.dart';
import '../../reviews/widgets/place_local_tip_preview.dart';
import '../data/restaurant_repository.dart';
import '../widgets/owner_header.dart';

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
                      child: _GuestReviews(
                        key: ValueKey(selected.id),
                        restaurant: selected,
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

class _GuestReviews extends StatefulWidget {
  const _GuestReviews({super.key, required this.restaurant});

  final Restaurant restaurant;

  @override
  State<_GuestReviews> createState() => _GuestReviewsState();
}

class _GuestReviewsState extends State<_GuestReviews> {
  late final _repository = context.read<ReviewRepository>();
  late final _restaurantReviews = _repository.watchReviews(
    ReviewTargetType.restaurant,
    widget.restaurant.id,
  );
  late final _placeReviews = _repository.watchReviews(
    ReviewTargetType.place,
    widget.restaurant.placeId,
  );

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Review>>(
    stream: _restaurantReviews,
    builder: (context, restaurant) => StreamBuilder<List<Review>>(
      stream: _placeReviews,
      builder: (context, place) {
        final reviews = [...?restaurant.data, ...?place.data]
          ..sort(
            (a, b) => (b.createdAt?.millisecondsSinceEpoch ?? 0).compareTo(
              a.createdAt?.millisecondsSinceEpoch ?? 0,
            ),
          );
        final error = restaurant.error ?? place.error;
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          children: [
            if (error != null)
              Text(errorMessage(context.l10n, error))
            else if (!restaurant.hasData || !place.hasData)
              const LoadingView()
            else if (reviews.isEmpty)
              EmptyState(
                message: context.l10n.owner_reviewsEmpty,
                icon: Icons.rate_review_outlined,
              ),
            for (final review in reviews)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _ReviewCard(review: review),
              ),
            PlaceLocalTipPreview(
              placeId: widget.restaurant.placeId,
              showAll: true,
            ),
          ],
        );
      },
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
