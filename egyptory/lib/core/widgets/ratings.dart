import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'l10n_x.dart';

/// Five stars, filled gold (#E0A100) with pale blue empty stars, like the
/// wireframes (Fig. 8, 9, 10). Pass [onChanged] to make it an input.
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.size = 18,
    this.onChanged,
    this.gap = 2,
    this.filledColor = AppColors.deepGold,
    this.emptyColor = AppColors.borderStrong,
  });

  final double rating;
  final double size;
  final ValueChanged<int>? onChanged;

  /// Space between stars (1 to 3 in lists, 6 on poster headers).
  final double gap;
  final Color filledColor;
  final Color emptyColor;

  Widget _star(int i) {
    final Widget star;
    if (rating >= i) {
      star = Icon(Icons.star_rounded, size: size, color: filledColor);
    } else if (rating >= i - 0.5) {
      star = Stack(
        children: [
          Icon(Icons.star_rounded, size: size, color: emptyColor),
          ClipRect(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 0.5,
              child: Icon(Icons.star_rounded, size: size, color: filledColor),
            ),
          ),
        ],
      );
    } else {
      star = Icon(Icons.star_rounded, size: size, color: emptyColor);
    }
    if (onChanged == null) return star;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged!(i),
      child: Padding(padding: const EdgeInsets.all(2), child: star),
    );
  }

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.ui_ratingOutOf(rating.toStringAsFixed(rating % 1 == 0 ? 0 : 1));
    return Semantics(
      label: label,
      excludeSemantics: onChanged == null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++) ...[
            if (i > 1) SizedBox(width: gap),
            _star(i),
          ],
        ],
      ),
    );
  }
}
