import 'package:flutter/material.dart';

import '../theme/app_button_styles.dart';
import '../theme/app_colors.dart';
import 'l10n_x.dart';

enum AppButtonVariant {
  /// Gold with the deeper-gold bottom edge. One per screen.
  primary,

  /// Navy fill, gold text ("Accept", "Lock plan").
  navy,

  /// Navy outline on white ("View plan", "Reject", "Sign in").
  outline,

  /// White fill, navy text, for dark photo overlays ("Veto").
  white,
}

enum AppButtonSize {
  /// 54px: full-width screen actions ("Generate my plan").
  large,

  /// 40px: card actions ("Request to join", "Accept").
  medium,

  /// 34px: buttons on photo overlays ("Boost", "Veto").
  compact,
}

/// The app's button, in every wireframe variant and size. Use this instead of
/// styling a Material button by hand.
///
/// With [expand] true (default) the button asks for the full available width,
/// so put it in a Column, or wrap it in `Expanded` inside a Row. Pass
/// `expand: false` for a button that hugs its label.
class AppButton extends StatelessWidget {
  const AppButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;

  /// Shows a spinner and ignores taps, keeping the button's look.
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final (height, fontSize, hPad) = switch (size) {
      AppButtonSize.large => (54.0, 16.0, 20.0),
      AppButtonSize.medium => (40.0, 13.0, 16.0),
      AppButtonSize.compact => (34.0, 12.0, 14.0),
    };

    var style = switch (variant) {
      AppButtonVariant.primary => AppButtonStyles.gold(lang, height: height, fontSize: fontSize, hPad: hPad),
      AppButtonVariant.navy => AppButtonStyles.navy(lang, height: height, fontSize: fontSize, hPad: hPad),
      AppButtonVariant.outline => AppButtonStyles.outline(lang, height: height, fontSize: fontSize, hPad: hPad),
      AppButtonVariant.white => AppButtonStyles.white(lang, height: height, fontSize: fontSize, hPad: hPad),
    };
    style = style.copyWith(minimumSize: WidgetStatePropertyAll(Size(expand ? double.infinity : 0, height)));

    final fg = switch (variant) {
      AppButtonVariant.navy => AppColors.sunGold,
      _ => AppColors.nileNavy,
    };

    final Widget content = loading
        ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.5, color: fg))
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: fontSize + 3), const SizedBox(width: 6)],
              Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          );

    final VoidCallback? action = loading ? () {} : onPressed;
    return Semantics(
      label: loading ? label : null,
      child: variant == AppButtonVariant.outline
          ? OutlinedButton(onPressed: action, style: style, child: content)
          : FilledButton(onPressed: action, style: style, child: content),
    );
  }
}

/// Round icon button: white circle with a navy icon over photos (back, close),
/// or a tinted circle (globe, add). Leave [onPressed] null for a static badge.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 40,
    this.iconSize,
    this.background = AppColors.white,
    this.foreground = AppColors.nileNavy,
    this.semanticLabel,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final double? iconSize;
  final Color background;
  final Color foreground;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onPressed != null,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, size: iconSize ?? size * 0.5, color: foreground),
          ),
        ),
      ),
    );
  }
}

/// White circular back button used on poster headers. Mirrors in Arabic.
class BackCircleButton extends StatelessWidget {
  const BackCircleButton({super.key, this.onPressed, this.size = 40});

  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) => CircleIconButton(
        icon: Icons.chevron_left_rounded,
        iconSize: size * 0.65,
        size: size,
        semanticLabel: context.l10n.common_back,
        onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
      );
}
