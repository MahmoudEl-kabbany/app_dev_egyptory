import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'l10n_x.dart';
import 'poster_art.dart';
import 'poster_widgets.dart';

/// Round shortcut (city hub): 52px sky circle, lapis icon, 12px w700 navy
/// label below. Width 76.
class CircleShortcut extends StatelessWidget {
  const CircleShortcut({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        width: 76,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(color: AppColors.skyTint, shape: BoxShape.circle),
                child: Icon(icon, size: 24, color: AppColors.lapisBlue),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body(context.lang, size: 12, weight: FontWeight.w700, color: AppColors.nileNavy, height: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// City picker circle: 64px art (or photo) circle. The selected one gets a white
/// 3px then gold 6px ring and a bolder navy label.
class CityCircle extends StatelessWidget {
  const CityCircle({
    super.key,
    required this.name,
    this.image,
    this.art = PosterArtStyle.pyramids,
    this.selected = false,
    this.onTap,
  });

  final String name;
  final ImageProvider? image;
  final PosterArtStyle art;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      excludeSemantics: true,
      child: SizedBox(
        width: 76,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 6px of room so the ring is not clipped by neighbours.
              Padding(
                padding: const EdgeInsets.all(6),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: selected
                        ? const [
                            BoxShadow(color: AppColors.white, spreadRadius: 3),
                            BoxShadow(color: AppColors.sunGold, spreadRadius: 6),
                          ]
                        : null,
                  ),
                  child: ClipOval(
                    child: SizedBox(width: 64, height: 64, child: PosterBackdrop(image: image, art: art)),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body(
                  context.lang,
                  size: 12,
                  weight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? AppColors.nileNavy : AppColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
