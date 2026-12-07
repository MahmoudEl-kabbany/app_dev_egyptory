import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';

/// OWNER: Rana Ali. A city hub theme filter: a 64px sky circle with an icon and
/// a label under it, like the wireframe's circles (`CityCircle`) but drawn with
/// an icon instead of a picture. The selected one gets the white 3px then gold
/// 6px ring and a bold navy label.
class ThemeCircle extends StatelessWidget {
  const ThemeCircle({super.key, required this.icon, required this.label, this.selected = false, this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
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
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(color: AppColors.skyTint, shape: BoxShape.circle),
                    child: Icon(icon, size: 30, color: selected ? AppColors.nileNavy : AppColors.lapisBlue),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body(
                  context.lang,
                  size: 12,
                  weight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? AppColors.nileNavy : AppColors.inkMuted,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
