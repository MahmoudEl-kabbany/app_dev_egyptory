import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/poster_looks.dart';

/// OWNER: Rana Ali. A city poster in the Explore map's "Featured posters"
/// strip, laid out like the shared `CityPosterCard` (Arabic name at the top,
/// the big English name at the bottom) but drawn from the city's own
/// [PosterLook], which can be a landmark drawing, with the number of places
/// under the name when there are any.
class CityArtPoster extends StatelessWidget {
  const CityArtPoster({
    super.key,
    required this.name,
    required this.nameAr,
    required this.look,
    this.countLabel,
    this.width = 120,
    this.height = 170,
    this.onTap,
  });

  final String name;
  final String nameAr;
  final PosterLook look;

  /// "12 places", or null when the city has none yet.
  final String? countLabel;
  final double width;
  final double height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: name,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: height,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Stack(
            fit: StackFit.expand,
            children: [
              look.scene(),
              if (look.nameFade)
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.5, 1],
                      colors: [AppColors.nileNavy.withValues(alpha: 0), AppColors.nileNavy.withValues(alpha: 0.9)],
                    ),
                  ),
                ),
              if (nameAr.isNotEmpty)
                PositionedDirectional(
                  top: 10,
                  start: 12,
                  end: 12,
                  child: ArabicText(nameAr, display: true, size: 17 / 0.8, maxLines: 1, color: look.arabicColor),
                ),
              PositionedDirectional(
                bottom: 10,
                start: 12,
                end: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Long names (ALEXANDRIA) shrink to fit instead of being cut off.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: PosterTitle(name, size: 34, color: look.nameColor),
                    ),
                    if (countLabel != null)
                      Text(
                        countLabel!,
                        maxLines: 1,
                        style: AppTextStyles.body(context.lang, size: 11, weight: FontWeight.w800, color: look.nameColor),
                      ),
                  ],
                ),
              ),
              if (onTap != null) Positioned.fill(child: Material(type: MaterialType.transparency, child: InkWell(onTap: onTap))),
            ],
          ),
        ),
      ),
    );
  }
}
