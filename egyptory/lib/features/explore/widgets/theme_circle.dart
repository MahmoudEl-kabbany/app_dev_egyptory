import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import 'art/place_art.dart';
import 'art/poster_art_kind.dart';

/// OWNER: Rana Ali. A city hub theme filter: a 64px circle with the theme's
/// art clipped to it and a label under it, like the wireframe's circles
/// (`CityCircle`). The selected one gets the white 3px then gold 6px ring and a
/// bold navy label. A circle the city has no place for is [enabled] = false:
/// faded and not tappable, so every city shows the same row.
class ThemeCircle extends StatelessWidget {
  const ThemeCircle({
    super.key,
    required this.art,
    required this.label,
    this.selected = false,
    this.enabled = true,
    this.onTap,
  });

  final PosterArtKind art;
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        width: 76,
        child: Opacity(
          opacity: enabled ? 1 : 0.35,
          child: InkWell(
            onTap: enabled ? onTap : null,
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
                              BoxShadow(
                                color: AppColors.white,
                                spreadRadius: 3,
                              ),
                              BoxShadow(
                                color: AppColors.sunGold,
                                spreadRadius: 6,
                              ),
                            ]
                          : null,
                    ),
                    child: SizedBox(
                      width: 64,
                      height: 64,
                      child: ClipOval(child: PlaceArt(art)),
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
      ),
    );
  }
}
