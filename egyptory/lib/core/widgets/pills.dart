import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_text_styles.dart';
import 'l10n_x.dart';

/// Small pill badge: `padding 6/12, 12px w800` (dense: `4/10, 11px`).
class Pill extends StatelessWidget {
  const Pill(
    this.label, {
    super.key,
    this.background = AppColors.sunGold,
    this.foreground = AppColors.nileNavy,
    this.icon,
    this.dense = false,
    this.fontSize,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  /// Compact variant used on photo overlays and inside cards (11px).
  final bool dense;

  /// Overrides the font size (the LOCAL badge is 10px).
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final size = fontSize ?? (dense ? 11 : 12);
    return DecoratedBox(
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadius.chip)),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: dense ? 10 : 12, vertical: dense ? 4 : 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: size + 2, color: foreground), const SizedBox(width: 4)],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body(context.lang, size: size, weight: FontWeight.w800, color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Which colours a selected [TagChip] uses.
enum TagChipTone {
  /// Gold fill, navy text (taste chips).
  gold,

  /// Navy fill, gold text (nationality filter) or white text ([onNavy]).
  navy,
}

/// Selectable pill chip: taste chips (Fig. 2), nationality filter (Fig. 10),
/// "30 s" / "Go deeper" (Fig. 5). Unselected: sky tint with navy text.
class TagChip extends StatelessWidget {
  const TagChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.tone = TagChipTone.gold,
    this.dense = false,
    this.whiteTextWhenNavy = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final TagChipTone tone;
  final bool dense;

  /// Navy tone with white text instead of gold ("30 s", "EN" in Fig. 5).
  final bool whiteTextWhenNavy;

  @override
  Widget build(BuildContext context) {
    final navy = tone == TagChipTone.navy;
    final bg = !selected ? AppColors.skyTint : (navy ? AppColors.nileNavy : AppColors.sunGold);
    final fg = !selected
        ? AppColors.nileNavy
        : (navy ? (whiteTextWhenNavy ? AppColors.white : AppColors.sunGold) : AppColors.nileNavy);
    const shape = StadiumBorder();
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: bg,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: dense ? 10 : 12, vertical: dense ? 4 : 6),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body(context.lang, size: dense ? 11 : 12, weight: FontWeight.w800, color: fg),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Featured" label: MUST be shown on every featured place (proposal 2D).
class FeaturedBadge extends StatelessWidget {
  const FeaturedBadge({super.key});

  @override
  Widget build(BuildContext context) => Pill(
        context.l10n.common_featured,
        icon: Icons.star_rounded,
        dense: true,
      );
}

/// "LOCAL · Luxor" badge for tips and reviews whose author's home city matches
/// (Fig. 10). Without a [city] it just says "Local".
class LocalBadge extends StatelessWidget {
  const LocalBadge({super.key, this.city});

  final String? city;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = city == null ? l10n.common_local : l10n.ui_localCity(city!);
    return Pill(AppTextStyles.upper(context.lang, text), dense: true, fontSize: 10);
  }
}

/// How a [MatchBadge] is drawn.
enum MatchBadgeStyle {
  /// Gold pill "92% match" (Join a trip cards).
  pill,

  /// Navy circle with gold "88%" (join requests, group match).
  circle,

  /// Sky-tint pill with lapis "71%" (secondary requester rows).
  soft,
}

/// Match score badge, driven by the AI matching percentage (0 to 100).
class MatchBadge extends StatelessWidget {
  const MatchBadge({super.key, required this.percent, this.style = MatchBadgeStyle.pill, this.size = 46});

  final int percent;
  final MatchBadgeStyle style;

  /// Diameter of the [MatchBadgeStyle.circle] variant.
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    switch (style) {
      case MatchBadgeStyle.pill:
        return Pill(l10n.ui_matchPill(percent));
      case MatchBadgeStyle.soft:
        return Pill(l10n.ui_percent(percent), background: AppColors.skyTint, foreground: AppColors.lapisBlue);
      case MatchBadgeStyle.circle:
        return Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: AppColors.nileNavy, shape: BoxShape.circle),
          child: Text(
            l10n.ui_percent(percent),
            style: AppTextStyles.body(context.lang, size: 14, weight: FontWeight.w800, color: AppColors.sunGold),
          ),
        );
    }
  }
}
