import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'l10n_x.dart';

/// One segment of a [SegmentedPill].
class SegmentedItem<T> {
  const SegmentedItem({required this.value, required this.label});

  final T value;
  final String label;
}

/// Segmented control: a pill with a navy "thumb" on the selected segment.
class SegmentedPill<T> extends StatelessWidget {
  const SegmentedPill({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.background = const Color(0xEBFFFFFF),
  });

  final List<SegmentedItem<T>> items;
  final T value;
  final ValueChanged<T> onChanged;

  /// 92% white so it reads on photo art.
  final Color background;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    Widget segment(SegmentedItem<T> item, {required bool shrink}) {
      final selected = item.value == value;
      final label = Text(
        item.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.body(
          lang,
          size: 12,
          weight: FontWeight.w800,
          color: selected ? AppColors.white : AppColors.nileNavy,
          height: 1.2,
        ),
      );
      final tile = Semantics(
        button: true,
        selected: selected,
        label: item.label,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(item.value),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: selected ? AppColors.nileNavy : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: label,
          ),
        ),
      );
      return shrink ? Flexible(child: tile) : tile;
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
        // Given a width limit (a screen), the segments share it and shorten
        // their labels instead of overflowing; with no limit it hugs its labels.
        builder: (context, constraints) {
          final bounded = constraints.hasBoundedWidth;
          // Align keeps the pill as wide as its labels even in a tight parent
          // (a ListView), starting at the left like the wireframes.
          return Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1,
            heightFactor: 1,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [for (final item in items) segment(item, shrink: bounded)],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Tab strip with a 3px gold underline on the selected tab and a hairline
/// under the whole strip (Join a trip, Reviews / Local tips / About, photos).
/// For tabs that swipe, use `TabBar`: the theme gives it the same look.
class UnderlineTabs extends StatelessWidget {
  const UnderlineTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.gap = 18,
    this.padding = const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 0),
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final double gap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return Container(
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.divider))),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Semantics(
                button: true,
                selected: i == selectedIndex,
                label: labels[i],
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(i),
                  child: Container(
                    padding: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: i == selectedIndex ? AppColors.sunGold : Colors.transparent, width: 3),
                      ),
                    ),
                    child: Text(
                      labels[i],
                      style: AppTextStyles.body(
                        lang,
                        size: 13,
                        weight: i == selectedIndex ? FontWeight.w800 : FontWeight.w600,
                        color: i == selectedIndex ? AppColors.nileNavy : AppColors.inkMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
