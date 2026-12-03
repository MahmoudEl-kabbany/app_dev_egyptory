import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../../reviews/widgets/place_reviews_tab.dart';

/// OWNER: Rana Ali. Place page (Fig. 10): poster header + tabs Reviews /
/// Local tips / About. The Reviews tab is Magdy's [PlaceReviewsTab]
/// (integration contract). STARTER: tabs wired, About shows description.
/// TODO(rana): poster art, rating header, local tips tab (ReviewRepository.watchTips),
/// "Add to plan" action.
class PlaceScreen extends StatelessWidget {
  const PlaceScreen({super.key, required this.placeId});

  final String placeId;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Place?>(
      stream: context.read<PlacesRepository>().watchPlace(placeId),
      builder: (context, snap) {
        if (snap.hasError) return Scaffold(appBar: AppBar(), body: ErrorView(error: snap.error));
        if (snap.connectionState == ConnectionState.waiting) return const Scaffold(body: LoadingView());
        final place = snap.data;
        if (place == null) return Scaffold(appBar: AppBar(), body: const EmptyState(message: 'Place not found'));
        final lang = context.lang;
        return DefaultTabController(
          length: 3,
          child: Scaffold(
            body: NestedScrollView(
              headerSliverBuilder: (_, _) => [
                SliverAppBar(
                  pinned: true,
                  expandedHeight: 240,
                  flexibleSpace: FlexibleSpaceBar(
                    background: PosterHeader(title: place.name(lang), height: 240),
                  ),
                  bottom: const TabBar(tabs: [Tab(text: 'Reviews'), Tab(text: 'Local tips'), Tab(text: 'About')]),
                ),
              ],
              body: TabBarView(
                children: [
                  PlaceReviewsTab(placeId: place.id), // Magdy
                  const EmptyState(message: 'Local tips: coming soon', icon: Icons.tips_and_updates_outlined),
                  ListView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    children: [
                      Text((lang == 'ar' ? place.descriptionAr : place.descriptionEn) ?? ''),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(spacing: AppSpacing.sm, children: [for (final t in place.tags) Chip(label: Text(t))]),
                      if (place.featured) const Padding(padding: EdgeInsets.only(top: AppSpacing.md), child: FeaturedBadge()),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
