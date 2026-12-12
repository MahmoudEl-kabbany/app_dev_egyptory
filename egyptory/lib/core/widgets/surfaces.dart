import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_text_styles.dart';
import 'l10n_x.dart';

/// Which look an [AppCard] has.
enum AppCardTone {
  /// White with a 1px hairline border (Join a trip, requests).
  outline,

  /// Sky-tint panel, no border (group match, summary).
  soft,

  /// White with a 2px gold border (LOCAL tips).
  highlight,
}

/// Standard card: radius 18 (22 for postcard-sized cards).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.tone = AppCardTone.outline,
    this.radius = AppRadius.card,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
  });

  final Widget child;
  final AppCardTone tone;
  final double radius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: switch (tone) {
        AppCardTone.outline => const BorderSide(color: AppColors.divider),
        AppCardTone.soft => BorderSide.none,
        AppCardTone.highlight => const BorderSide(color: AppColors.sunGold, width: 2),
      },
    );
    return Material(
      color: tone == AppCardTone.soft ? AppColors.skyTint : AppColors.white,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}

/// Sparkle callout for anything the AI wrote: match reasons ("You both picked
/// street food..."), review summaries, "AI orders stops by distance...".
///
/// With a [title] it becomes the summary card (title, optional [caption] such
/// as "AI · 38 reviews", then the text).
class AiCallout extends StatelessWidget {
  const AiCallout({super.key, required this.text, this.title, this.caption, this.dense = false});

  final String text;
  final String? title;
  final String? caption;

  /// Smaller callout used inside cards (radius 12).
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final sparkle = Icon(
      Icons.auto_awesome,
      size: dense ? 16 : 20,
      color: AppColors.lapisBlue,
      semanticLabel: context.l10n.ui_ai,
    );

    final Widget content;
    if (title == null) {
      content = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sparkle,
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: AppTextStyles.body(lang, size: 12, weight: FontWeight.w600, color: AppColors.nileNavy, height: 1.4)),
          ),
        ],
      );
    } else {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              sparkle,
              const SizedBox(width: 8),
              Expanded(child: Text(title!, style: AppTextStyles.body(lang, size: 13, weight: FontWeight.w800, color: AppColors.nileNavy))),
              if (caption != null)
                Text(caption!, style: AppTextStyles.body(lang, size: 11, weight: FontWeight.w600, color: AppColors.inkMuted)),
            ],
          ),
          const SizedBox(height: 6),
          Text(text, style: AppTextStyles.body(lang, size: 12, height: 1.4)),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: dense ? const EdgeInsets.symmetric(horizontal: 10, vertical: 8) : const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.skyTint,
        borderRadius: BorderRadius.circular(dense ? 12 : AppRadius.card),
      ),
      child: content,
    );
  }
}

/// Sky-tint info strip with an optional icon and action link:
/// "Who can request: everyone · ages 20 to 40   Edit".
class InfoBanner extends StatelessWidget {
  const InfoBanner({super.key, required this.text, this.icon, this.actionLabel, this.onAction});

  final String text;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: AppColors.skyTint, borderRadius: BorderRadius.circular(AppRadius.input)),
      child: Row(
        children: [
          if (icon != null) ...[Icon(icon, size: 20, color: AppColors.nileNavy), const SizedBox(width: 10)],
          Expanded(
            child: Text(text, style: AppTextStyles.body(lang, size: 12, weight: FontWeight.w600, color: AppColors.nileNavy, height: 1.4)),
          ),
          if (actionLabel != null)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 10),
                child: Text(actionLabel!, style: AppTextStyles.body(lang, size: 12, weight: FontWeight.w800, color: AppColors.lapisBlue)),
              ),
            ),
        ],
      ),
    );
  }
}

/// The 44x5 drag handle at the top of a sheet.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          width: 44,
          height: 5,
          decoration: BoxDecoration(color: AppColors.handle, borderRadius: BorderRadius.circular(3)),
        ),
      );
}

/// White sheet with a rounded top (radius 30) and a drag handle: the bottom
/// panel of Snap and Listen, the meeting point and the photo visibility sheet.
/// For real bottom sheets, `showModalBottomSheet` already uses this look.
class PosterSheet extends StatelessWidget {
  const PosterSheet({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 0),
    this.showHandle = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Draw the handle. Ignored inside a modal bottom sheet, where the sheet
  /// theme already draws one: two handles stacked looked like a bug.
  final bool showHandle;

  @override
  Widget build(BuildContext context) {
    final inModalSheet = context.findAncestorWidgetOfExactType<BottomSheet>() != null;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadiusDirectional.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showHandle && !inModalSheet) ...[const SheetHandle(), const SizedBox(height: 12)],
          child,
        ],
      ),
    );
  }
}

/// One column of a [StatsRow].
class StatItem {
  const StatItem({required this.value, required this.label});
  final String value;
  final String label;
}

/// "6 plans joined | 4.8 trip-mate rating | 2 cities explored" between two
/// hairlines.
class StatsRow extends StatelessWidget {
  const StatsRow({super.key, required this.items});

  final List<StatItem> items;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(item.value, style: AppTextStyles.body(lang, size: 18, weight: FontWeight.w800, color: AppColors.nileNavy)),
                  Text(
                    item.label,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body(lang, size: 11, weight: FontWeight.w600, color: AppColors.inkMuted),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Rounded progress bar: "7 of 27 explored" (8px) and distance bars (6px).
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.color = AppColors.sunGold,
    this.trackColor = AppColors.skyTint,
  });

  /// 0 to 1.
  final double value;
  final double height;
  final Color color;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    return Semantics(
      value: '${(v * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: Container(
          height: height,
          color: trackColor,
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: v,
            child: DecoratedBox(
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(height / 2)),
              child: SizedBox(height: height),
            ),
          ),
        ),
      ),
    );
  }
}
