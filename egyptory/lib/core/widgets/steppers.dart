import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'l10n_x.dart';

/// "7 days  − +" pill (Plan trip): 48px high, fully rounded, sky tint.
class DaysStepper extends StatelessWidget {
  const DaysStepper({super.key, required this.days, required this.onChanged, this.min = 1, this.max = 30});

  final int days;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.lang;
    return Container(
      height: 48,
      padding: const EdgeInsetsDirectional.only(start: 18, end: 6),
      decoration: BoxDecoration(color: AppColors.skyTint, borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.ui_daysCount(days),
              style: AppTextStyles.body(lang, size: 14, weight: FontWeight.w800, color: AppColors.nileNavy),
            ),
          ),
          _StepButton(icon: Icons.remove_rounded, tooltip: l10n.ui_decrease, onTap: days > min ? () => onChanged(days - 1) : null),
          _StepButton(icon: Icons.add_rounded, tooltip: l10n.ui_increase, onTap: days < max ? () => onChanged(days + 1) : null),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onTap,
        tooltip: tooltip,
        icon: Icon(icon, size: 22),
        color: AppColors.lapisBlue,
        disabledColor: AppColors.hint,
        constraints: const BoxConstraints.tightFor(width: 40, height: 40),
        padding: EdgeInsets.zero,
      );
}

/// Row of numbered day circles (Timeline): 40px, the selected one gold with
/// navy text, the others sky tint. [selected] is 1-based.
class DayCircles extends StatelessWidget {
  const DayCircles({super.key, required this.count, required this.selected, required this.onChanged});

  final int count;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var d = 1; d <= count; d++) ...[
            if (d > 1) const SizedBox(width: 10),
            Semantics(
              button: true,
              selected: d == selected,
              label: context.l10n.ui_dayN(d),
              excludeSemantics: true,
              child: Material(
                color: d == selected ? AppColors.sunGold : AppColors.skyTint,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => onChanged(d),
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Center(
                      child: Text('$d', style: AppTextStyles.body(lang, size: 14, weight: FontWeight.w800, color: AppColors.nileNavy)),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
