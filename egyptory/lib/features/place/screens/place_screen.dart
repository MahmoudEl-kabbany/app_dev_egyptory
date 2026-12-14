import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/city_themes.dart';
import '../../explore/data/places_repository.dart';
import '../../explore/widgets/hub_place_card.dart';
import '../../explore/widgets/place_photo.dart';
import '../../passport/widgets/check_in_button.dart';
import '../../reviews/widgets/place_reviews_tab.dart';
import '../../reviews/widgets/place_tips_tab.dart';
import '../../snap/snap_paths.dart';

/// Height of the photo header.
const double placeHeaderHeight = 300;

/// How far the white sheet rides up over the photo.
const double _sheetOverlap = 28;

/// OWNER: Rana Ali. Place page: the place's real photo with its title on a
/// navy fade, then a white sheet with the Arabic name, rating, type / visit
/// time / open status, About, "Inside this place" (its sub-elements), the Snap
/// & Listen and Add to plan actions, and Magdy's [PlaceReviewsTab] below.
class PlaceScreen extends StatelessWidget {
  const PlaceScreen({
    super.key,
    required this.placeId,
    this.now = DateTime.now,
  });

  final String placeId;

  /// The clock for the open status (tests pass a fixed time).
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Place?>(
      stream: context.read<PlacesRepository>().watchPlace(placeId),
      builder: (context, snap) {
        if (snap.hasError) {
          return _StateScaffold(child: ErrorView(error: snap.error));
        }
        if (snap.connectionState == ConnectionState.waiting) {
          return const _StateScaffold(child: LoadingView());
        }
        final place = snap.data;
        if (place == null) {
          return _StateScaffold(
            child: EmptyState(
              message: context.l10n.place_notFound,
              icon: Icons.place_outlined,
            ),
          );
        }
        return _RestaurantPageTap(
          restaurantId: place.restaurantId,
          child: DefaultTabController(
            length: 2,
            child: Scaffold(
              backgroundColor: AppColors.white,
              body: NestedScrollView(
                headerSliverBuilder: (_, _) => [
                  SliverToBoxAdapter(
                    child: _PlaceHeader(place: place, now: now()),
                  ),
                  // Keep the tabs visible while the place details scroll.
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _TabsHeader(
                      TabBar(
                        tabs: [
                          Tab(text: context.l10n.place_reviews),
                          Tab(text: context.l10n.reviews_tips),
                        ],
                      ),
                    ),
                  ),
                ],
                body: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: TabBarView(
                    children: [
                      PlaceReviewsTab(
                        placeId: place.id,
                        showAllLocalTips: place.type == PlaceType.restaurant,
                      ),
                      PlaceTipsTab(placeId: place.id),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RestaurantPageTap extends StatefulWidget {
  const _RestaurantPageTap({required this.restaurantId, required this.child});

  final String? restaurantId;
  final Widget child;

  @override
  State<_RestaurantPageTap> createState() => _RestaurantPageTapState();
}

class _RestaurantPageTapState extends State<_RestaurantPageTap> {
  @override
  void initState() {
    super.initState();
    if (widget.restaurantId != null) unawaited(_record());
  }

  Future<void> _record() async {
    try {
      await FirebaseFunctions.instanceFor(region: 'europe-west1')
          .httpsCallable('recordRestaurantPageTap')
          .call({'restaurantId': widget.restaurantId});
    } catch (error) {
      debugPrint(
        'PlaceScreen: restaurant page tap could not be recorded: $error',
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Loading / error / not-found: a plain white page with the back button.
class _StateScaffold extends StatelessWidget {
  const _StateScaffold({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.white,
    body: SafeArea(
      child: Stack(
        children: [
          Positioned.fill(child: child),
          const PositionedDirectional(
            top: AppSpacing.sm,
            start: AppSpacing.md,
            child: _Back(),
          ),
        ],
      ),
    ),
  );
}

class _Back extends StatelessWidget {
  const _Back();

  @override
  Widget build(BuildContext context) => BackCircleButton(
    key: const ValueKey('placeBack'),
    onPressed: () =>
        context.canPop() ? context.pop() : context.go(AppRoutes.explore),
  );
}

/// Everything above the reviews list.
class _PlaceHeader extends StatelessWidget {
  const _PlaceHeader({required this.place, required this.now});

  final Place place;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: placeHeaderHeight + top,
          child: _Photo(place: place),
        ),
        PositionedDirectional(
          top: top + AppSpacing.sm,
          start: AppSpacing.md,
          child: const _Back(),
        ),
        Padding(
          padding: EdgeInsets.only(
            top: placeHeaderHeight + top - _sheetOverlap,
          ),
          child: _Sheet(place: place, now: now),
        ),
      ],
    );
  }
}

/// The photo, a navy fade from mid-height down, and the white Bebas title on
/// the fade (never straight on the busy photo).
class _Photo extends StatelessWidget {
  const _Photo({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      KeyedSubtree(key: const ValueKey('placePhoto'), child: PlacePhoto(place)),
      // A light navy veil at the top so the back button sits on calm ground.
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0, 0.25, 0.45, 1],
            colors: [
              AppColors.nileNavy.withValues(alpha: 0.35),
              AppColors.nileNavy.withValues(alpha: 0),
              AppColors.nileNavy.withValues(alpha: 0),
              AppColors.nileNavy.withValues(alpha: 0.9),
            ],
          ),
        ),
      ),
      PositionedDirectional(
        start: AppSpacing.screen,
        end: AppSpacing.screen,
        bottom: _sheetOverlap + AppSpacing.md,
        child: PosterTitle(
          place.nameEn,
          size: 44,
          color: AppColors.white,
          maxLines: 2,
        ),
      ),
    ],
  );
}

/// The white sheet with the place's details and actions.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.place, required this.now});

  final Place place;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.lang;
    final status = openStatus(place, now);
    final open = status == OpenStatus.openNow;
    final description = place.descriptionEn ?? '';
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.screen,
          AppSpacing.lg,
          AppSpacing.screen,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: place.nameAr.isEmpty
                      ? const SizedBox.shrink()
                      : Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: ArabicText(
                            place.nameAr,
                            display: true,
                            size: 24,
                            color: AppColors.nileNavy,
                            maxLines: 2,
                          ),
                        ),
                ),
                if (place.ratingAvg > 0) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Semantics(
                    label: l10n.place_ratingLabel(
                      place.ratingAvg.toStringAsFixed(1),
                    ),
                    excludeSemantics: true,
                    child: Pill(
                      place.ratingAvg.toStringAsFixed(1),
                      key: const ValueKey('placeRating'),
                      icon: Icons.star_rounded,
                      background: AppColors.skyTint,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.chipGap,
              runSpacing: AppSpacing.chipGap,
              children: [
                Pill(
                  placeTypeLabel(l10n, place.type),
                  background: AppColors.skyTint,
                ),
                Pill(
                  l10n.explore_hubVisit(place.avgVisitMin),
                  icon: Icons.schedule_rounded,
                  background: AppColors.skyTint,
                ),
                Pill(
                  switch (status) {
                    OpenStatus.openNow => l10n.explore_hubOpenNow,
                    OpenStatus.closedNow => l10n.explore_hubClosedNow,
                    OpenStatus.closedToday => l10n.explore_hubClosedToday,
                  },
                  key: const ValueKey('placeStatus'),
                  background: open ? AppColors.success : AppColors.skyTint,
                  foreground: open ? AppColors.white : AppColors.inkMuted,
                ),
                if (isHiddenGem(place))
                  Pill(
                    l10n.explore_hubHiddenGem,
                    background: AppColors.goldTint,
                  ),
                if (place.featured) const FeaturedBadge(),
              ],
            ),
            if (description.isNotEmpty) ...[
              _SectionTitle(l10n.place_about),
              Text(
                description,
                style: AppTextStyles.body(
                  lang,
                  size: 15,
                  color: AppColors.ink,
                  height: 1.55,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            _SnapListenButton(placeId: place.id),
            AppButton(
              place.type == PlaceType.restaurant
                  ? l10n.trips_planTrip
                  : l10n.place_addToPlan,
              key: const ValueKey('placeAddToPlan'),
              icon: Icons.add_rounded,
              variant: AppButtonVariant.outline,
              onPressed: () =>
                  context.push(AppRoutes.newTrip(cityId: place.cityId)),
            ),
            const SizedBox(height: AppSpacing.md),
            CheckInButton(place: place),
          ],
        ),
      ),
    );
  }
}

/// The Snap & Listen button, shown only when the place has at least one
/// sub-element (something Snap & Listen can tell the story of). The
/// sub-elements themselves are never listed on the page.
class _SnapListenButton extends StatefulWidget {
  const _SnapListenButton({required this.placeId});

  final String placeId;

  @override
  State<_SnapListenButton> createState() => _SnapListenButtonState();
}

class _SnapListenButtonState extends State<_SnapListenButton> {
  late final Future<List<SubElement>> _subs = context
      .read<PlacesRepository>()
      .getSubElements(widget.placeId);

  @override
  Widget build(BuildContext context) => FutureBuilder<List<SubElement>>(
    future: _subs,
    builder: (context, snap) {
      final subs = snap.data ?? const <SubElement>[];
      if (subs.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppButton(
            context.l10n.place_snapListen,
            key: const ValueKey('placeSnap'),
            icon: Icons.photo_camera_outlined,
            onPressed: () => context.push(SnapPaths.forPlace(widget.placeId)),
          ),
          const SizedBox(height: AppSpacing.md - AppSpacing.xs),
        ],
      );
    },
  );
}

/// Pins the Reviews / Tips tab bar under the place header.
class _TabsHeader extends SliverPersistentHeaderDelegate {
  const _TabsHeader(this.tabs);

  final TabBar tabs;

  @override
  double get minExtent => tabs.preferredSize.height;

  @override
  double get maxExtent => tabs.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => ColoredBox(color: AppColors.white, child: tabs);

  @override
  bool shouldRebuild(_TabsHeader old) => old.tabs != tabs;
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      top: AppSpacing.lg,
      bottom: AppSpacing.sm,
    ),
    child: Text(
      text,
      style: AppTextStyles.body(
        context.lang,
        size: 18,
        weight: FontWeight.w800,
        color: AppColors.nileNavy,
      ),
    ),
  );
}
