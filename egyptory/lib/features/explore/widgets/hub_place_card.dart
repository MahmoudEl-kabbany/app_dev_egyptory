import 'package:flutter/material.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../data/city_themes.dart';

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

/// OWNER: Rana Ali. One place on the city hub: a coloured block with the type
/// icon, the names, a type chip, a "Hidden gem" chip, stars (only with a
/// rating), the visit time and whether it is open now.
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
    return Semantics(
      button: true,
      label: place.nameEn,
      excludeSemantics: true,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Thumb(type: place.type, featured: place.featured),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          place.nameEn,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.body(lang, size: 15, weight: FontWeight.w800, color: AppColors.nileNavy),
                        ),
                      ),
                      if (place.featured) ...[const SizedBox(width: 8), const FeaturedBadge()],
                    ],
                  ),
                  if (place.nameAr.isNotEmpty)
                    ArabicText(place.nameAr, size: 12, color: AppColors.inkMuted, maxLines: 1, height: 1.4),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TagChip(label: placeTypeLabel(l10n, place.type), dense: true),
                      if (isHiddenGem(place)) TagChip(label: l10n.explore_hubHiddenGem, dense: true, selected: true),
                      if (place.ratingAvg > 0) RatingStars(rating: place.ratingAvg, size: 14, gap: 1),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.schedule_rounded, size: 14, color: AppColors.inkMuted),
                          const SizedBox(width: 4),
                          Text(
                            l10n.explore_hubVisit(place.avgVisitMin),
                            style: AppTextStyles.body(lang, size: 12, weight: FontWeight.w600, color: AppColors.inkMuted),
                          ),
                        ],
                      ),
                      Pill(
                        switch (status) {
                          OpenStatus.openNow => l10n.explore_hubOpenNow,
                          OpenStatus.closedNow => l10n.explore_hubClosedNow,
                          OpenStatus.closedToday => l10n.explore_hubClosedToday,
                        },
                        dense: true,
                        background: open ? AppColors.success : AppColors.skyTint,
                        foreground: open ? AppColors.white : AppColors.inkMuted,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 64px coloured block with the place type's icon (gold-tinted when featured).
class _Thumb extends StatelessWidget {
  const _Thumb({required this.type, required this.featured});

  final PlaceType type;
  final bool featured;

  @override
  Widget build(BuildContext context) => Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: featured ? AppColors.goldTint : AppColors.skyTint,
          borderRadius: BorderRadius.circular(AppRadius.card - 4),
        ),
        child: Icon(iconForPlaceType(type), size: 30, color: featured ? AppColors.deepGold : AppColors.lapisBlue),
      );
}
