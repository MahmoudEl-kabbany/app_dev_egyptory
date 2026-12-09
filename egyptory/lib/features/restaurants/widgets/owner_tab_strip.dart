import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';

class OwnerTabStrip extends StatelessWidget {
  const OwnerTabStrip({super.key, required this.selected});

  final int selected;

  static const _routes = [
    AppRoutes.ownerListing,
    AppRoutes.ownerFeaturing,
    AppRoutes.ownerReviews,
  ];

  @override
  Widget build(BuildContext context) {
    final labels = [
      context.l10n.nav_listing,
      context.l10n.nav_featuring,
      context.l10n.nav_reviews,
    ];
    return Row(
      children: [
        for (var index = 0; index < labels.length; index++)
          Expanded(
            child: InkWell(
              onTap: () => context.go(_routes[index]),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: selected == index
                          ? AppColors.sunGold
                          : AppColors.divider,
                      width: selected == index ? 3 : 1,
                    ),
                  ),
                ),
                child: Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected == index
                        ? AppColors.nileNavy
                        : AppColors.inkMuted,
                    fontWeight: selected == index
                        ? FontWeight.w800
                        : FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
