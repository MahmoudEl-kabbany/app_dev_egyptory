import 'package:flutter/material.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../data/city_themes.dart';
import 'place_photo.dart';

/// OWNER: Rana Ali. The English label of a place type ("Temple", "Museum").
String placeTypeLabel(AppLocalizations l10n, PlaceType type) => switch (type) {
      PlaceType.monument => l10n.explore_typeMonument,
      PlaceType.museum => l10n.explore_typeMuseum,
      PlaceType.mosque => l10n.explore_typeMosque,
      PlaceType.church => l10n.explore_typeChurch,
      PlaceType.temple => l10n.explore_typeTemple,
      PlaceType.market => l10n.explore_typeMarket,
      PlaceType.nature => l10n.explore_typeNature,
      PlaceType.viewpoint => l10n.explore_typeViewpoint,
      PlaceType.restaurant => l10n.explore_typeRestaurant,
      PlaceType.cafe => l10n.explore_typeCafe,
      PlaceType.other => l10n.explore_typeOther,
    };

/// Height of the photo on top of the card (Discover.png's cards).
const double hubCardPosterHeight = 130;

/// The soft shadow of the Join-a-trip cards (navy, very light).
final List<BoxShadow> hubCardShadow = [
  BoxShadow(color: AppColors.nileNavy.withValues(alpha: 0.08), blurRadius: 18, offset: const Offset(0, 6)),
];

/// OWNER: Rana Ali. One place on the city hub, in the Join-a-trip card style
/// (Discover.png): the place's real photo with its solid chips (rating, Hidden gem,
/// Featured, open status), then the names and a "Type · ~N min" line.
class HubPlaceCard extends StatelessWidget {
  const HubPlaceCard({super.key, required this.place, required this.status, required this.onTap});

  final Place place;
  final OpenStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.lang;
    final open = status == OpenStatus.openNow;
    final radius = BorderRadius.circular(AppRadius.card);
    return Semantics(
      button: true,
      label: place.nameEn,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: AppColors.white, borderRadius: radius, boxShadow: hubCardShadow),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
                  child: SizedBox(
                    height: hubCardPosterHeight,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        PlacePhoto(place, card: true),
                        PositionedDirectional(
                          top: 12,
                          start: 12,
                          end: place.featured ? 110 : 12,
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (place.ratingAvg > 0)
                                Pill(
                                  place.ratingAvg.toStringAsFixed(1),
                                  key: const ValueKey('hubCardRating'),
                                  icon: Icons.star_rounded,
                                  dense: true,
                                ),
                              if (isHiddenGem(place))
                                Pill(l10n.explore_hubHiddenGem, dense: true, background: AppColors.white),
                            ],
                          ),
                        ),
                        if (place.featured) const PositionedDirectional(top: 12, end: 12, child: FeaturedBadge()),
                        PositionedDirectional(
                          bottom: 10,
                          end: 12,
                          child: Pill(
                            switch (status) {
                              OpenStatus.openNow => l10n.explore_hubOpenNow,
                              OpenStatus.closedNow => l10n.explore_hubClosedNow,
                              OpenStatus.closedToday => l10n.explore_hubClosedToday,
                            },
                            dense: true,
                            background: open ? AppColors.success : AppColors.white,
                            foreground: open ? AppColors.white : AppColors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.nameEn,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body(lang, size: 17, weight: FontWeight.w800, color: AppColors.nileNavy, height: 1.25),
                      ),
                      if (place.nameAr.isNotEmpty)
                        ArabicText(place.nameAr, size: 12, color: AppColors.inkMuted, maxLines: 1, height: 1.5),
                      const SizedBox(height: 4),
                      Text(
                        l10n.explore_hubMeta(placeTypeLabel(l10n, place.type), place.avgVisitMin),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body(lang, size: 13, weight: FontWeight.w600, color: AppColors.inkMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
