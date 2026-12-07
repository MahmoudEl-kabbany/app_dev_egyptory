import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_text_styles.dart';
import 'l10n_x.dart';

/// Text field with the wireframe layout: a small uppercase letter-spaced label
/// above, then a 52px field (radius 16, 1.5px #C9D8F5 border) with a lapis
/// leading icon. Password fields get a "Show / Hide" link.
class LabeledTextField extends StatefulWidget {
  const LabeledTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.leadingIcon,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onFieldSubmitted,
    this.validator,
    this.errorText,
    this.enabled = true,
    this.autofillHints,
    this.inputFormatters,
    this.maxLines = 1,
    this.focusNode,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final IconData? leadingIcon;

  /// Password field: shows the Show/Hide link.
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final FormFieldValidator<String>? validator;
  final String? errorText;
  final bool enabled;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final FocusNode? focusNode;

  @override
  State<LabeledTextField> createState() => _LabeledTextFieldState();
}

class _LabeledTextFieldState extends State<LabeledTextField> {
  late bool _hidden = widget.obscureText;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final l10n = context.l10n;
    final hasIcon = widget.leadingIcon != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 6),
          child: Text(AppTextStyles.upper(lang, widget.label), style: AppTextStyles.label(lang)),
        ),
        Semantics(
          label: widget.label,
          child: TextFormField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            obscureText: _hidden,
            enabled: widget.enabled,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            onChanged: widget.onChanged,
            onFieldSubmitted: widget.onFieldSubmitted,
            validator: widget.validator,
            autofillHints: widget.autofillHints,
            inputFormatters: widget.inputFormatters,
            maxLines: widget.obscureText ? 1 : widget.maxLines,
            style: AppTextStyles.body(lang, size: 15, weight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: widget.hint,
              errorText: widget.errorText,
              prefixIcon: hasIcon
                  ? Padding(
                      padding: const EdgeInsetsDirectional.only(start: 14, end: 10),
                      child: Icon(widget.leadingIcon, size: 20),
                    )
                  : null,
              prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
              contentPadding: EdgeInsetsDirectional.only(start: hasIcon ? 0 : 14, end: widget.obscureText ? 0 : 14, top: 14, bottom: 14),
              // suffixIcon (not suffix): a plain suffix is only drawn while the
              // field is focused, but Show/Hide must always be visible.
              suffixIcon: widget.obscureText
                  ? GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _hidden = !_hidden),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(start: 8, end: 14),
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            _hidden ? l10n.ui_show : l10n.ui_hide,
                            style: AppTextStyles.body(lang, size: 12, weight: FontWeight.w800, color: AppColors.lapisBlue),
                          ),
                        ),
                      ),
                    )
                  : null,
              suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            ),
          ),
        ),
      ],
    );
  }
}

/// How big an [OptionCard] is.
enum OptionCardSize {
  /// Role picker (Onboarding): 52px rounded-square icon, 24px check circle.
  large,

  /// Option list in a sheet (photo visibility): 40px round icon, 20px radio.
  compact,
}

/// Selectable card with an icon, title and subtitle: role picker (Traveler /
/// Restaurant owner) and "Who can see this photo?" options. The selected card
/// gets a gold border.
class OptionCard extends StatelessWidget {
  const OptionCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
    this.size = OptionCardSize.large,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback? onTap;
  final OptionCardSize size;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final large = size == OptionCardSize.large;
    final radius = BorderRadius.circular(large ? 20 : AppRadius.card);

    final Color bg = selected ? (large ? AppColors.goldTint : AppColors.skyTint) : AppColors.white;
    final BorderSide side = selected
        ? BorderSide(color: AppColors.sunGold, width: large ? 2.5 : 2)
        : BorderSide(color: large ? AppColors.borderStrong : AppColors.divider, width: large ? 1.5 : 1);

    final Widget leading = large
        ? Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: AppColors.nileNavy, borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, size: 26, color: AppColors.sunGold),
          )
        : Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: selected ? AppColors.nileNavy : AppColors.skyTint, shape: BoxShape.circle),
            child: Icon(icon, size: 20, color: selected ? AppColors.sunGold : AppColors.lapisBlue),
          );

    final Widget trailing = large
        ? Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? AppColors.sunGold : null,
              border: selected ? null : Border.all(color: AppColors.borderStrong, width: 2),
            ),
            child: selected ? const Icon(Icons.check_rounded, size: 16, color: AppColors.nileNavy) : null,
          )
        : Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? AppColors.sunGold : AppColors.white,
              border: Border.all(color: AppColors.nileNavy, width: 2),
            ),
          );

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: subtitle == null ? title : '$title. $subtitle',
      excludeSemantics: true,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: radius, side: side),
        child: InkWell(
          customBorder: RoundedRectangleBorder(borderRadius: radius),
          onTap: onTap,
          child: Padding(
            padding: large ? const EdgeInsets.all(16) : const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                leading,
                SizedBox(width: large ? 14 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: AppTextStyles.body(lang, size: large ? 16 : 14, weight: FontWeight.w800, color: AppColors.nileNavy)),
                      if (subtitle != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            subtitle!,
                            style: AppTextStyles.body(
                              lang,
                              size: large ? 13 : 12,
                              weight: large ? FontWeight.w600 : FontWeight.w400,
                              color: AppColors.inkMuted,
                              height: 1.35,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(width: large ? 14 : 12),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pill input with a round action button beside it (Snap "ask" bar): a 42px
/// sky-tint pill, and a 42px lapis circle (mic by default).
class PillTextField extends StatelessWidget {
  const PillTextField({
    super.key,
    required this.hint,
    required this.actionLabel,
    this.controller,
    this.onSubmitted,
    this.onAction,
    this.actionIcon = Icons.mic_rounded,
  });

  final String hint;

  /// Screen-reader / tooltip text for the round button.
  final String actionLabel;
  final TextEditingController? controller;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onAction;
  final IconData actionIcon;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 42,
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
            alignment: AlignmentDirectional.centerStart,
            decoration: BoxDecoration(color: AppColors.skyTint, borderRadius: BorderRadius.circular(21)),
            child: TextField(
              controller: controller,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.send,
              textAlignVertical: TextAlignVertical.center,
              style: AppTextStyles.body(lang, size: 13, color: AppColors.nileNavy),
              // Every border is cleared: the app-wide input theme sets
              // enabled/focused borders, which beat a plain `border: none`.
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: AppTextStyles.body(lang, size: 13, color: AppColors.inkMuted),
                filled: false,
                isDense: true,
                // The theme gives fields a 52px minimum; this pill is 42.
                constraints: const BoxConstraints(minHeight: 0),
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          label: actionLabel,
          excludeSemantics: true,
          child: Tooltip(
            message: actionLabel,
            child: Material(
              color: AppColors.lapisBlue,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onAction,
                child: SizedBox(width: 42, height: 42, child: Icon(actionIcon, size: 22, color: AppColors.white)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
