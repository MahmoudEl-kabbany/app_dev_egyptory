import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

/// Button styles taken from the wireframes. The gold button has a deeper-gold
/// bottom edge (`box-shadow: 0 4px 0 #E0A100`), drawn behind the button so it
/// does not change the button's layout size.
///
/// Prefer the `AppButton` widget in core/widgets; the theme uses [gold] and
/// [outline] for plain `FilledButton` and `OutlinedButton`.
abstract final class AppButtonStyles {
  /// Edge under gold buttons.
  static const List<BoxShadow> goldEdge = [
    BoxShadow(color: AppColors.deepGold, offset: Offset(0, 4)),
  ];

  static const _stadium = StadiumBorder();

  static WidgetStateProperty<T> _all<T>(T v) => WidgetStatePropertyAll<T>(v);

  /// Paints nothing extra: the style's backgroundColor shows.
  static Widget _plain(BuildContext context, Set<WidgetState> states, Widget? child) => child ?? const SizedBox.shrink();

  static ButtonStyle _base(String lang, double height, double fontSize, double hPad) => ButtonStyle(
        elevation: _all(0),
        shadowColor: _all(Colors.transparent),
        surfaceTintColor: _all(Colors.transparent),
        minimumSize: _all(Size.fromHeight(height)),
        padding: _all(EdgeInsets.symmetric(horizontal: hPad)),
        shape: _all(_stadium),
        textStyle: _all(AppTextStyles.body(lang, size: fontSize, weight: FontWeight.w800, color: AppColors.nileNavy)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.standard,
      );

  /// Gold primary button with the deeper-gold bottom edge.
  static ButtonStyle gold(String lang, {double height = 54, double fontSize = 16, double hPad = 20, bool edge = true}) =>
      _base(lang, height, fontSize, hPad).copyWith(
        backgroundColor: _all(Colors.transparent),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled) ? AppColors.hint : AppColors.nileNavy,
        ),
        overlayColor: _all(Colors.transparent),
        backgroundBuilder: (context, states, child) {
          final disabled = states.contains(WidgetState.disabled);
          final pressed = states.contains(WidgetState.pressed);
          return DecoratedBox(
            decoration: BoxDecoration(
              color: disabled ? AppColors.divider : (pressed ? AppColors.goldMid : AppColors.sunGold),
              borderRadius: BorderRadius.circular(999),
              boxShadow: (disabled || !edge) ? null : goldEdge,
            ),
            child: child,
          );
        },
      );

  /// Navy fill with gold text ("Accept", "Lock plan").
  static ButtonStyle navy(String lang, {double height = 54, double fontSize = 16, double hPad = 20}) =>
      _base(lang, height, fontSize, hPad).copyWith(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled) ? AppColors.divider : AppColors.nileNavy,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled) ? AppColors.hint : AppColors.sunGold,
        ),
        overlayColor: _all(AppColors.sunGold.withValues(alpha: 0.12)),
        // The theme's FilledButton style is gold() with a gold backgroundBuilder;
        // without our own builder that gold is painted under this button too.
        backgroundBuilder: _plain,
      );

  /// White fill with navy text (on dark photo overlays: "Veto").
  static ButtonStyle white(String lang, {double height = 54, double fontSize = 16, double hPad = 20}) =>
      _base(lang, height, fontSize, hPad).copyWith(
        backgroundColor: _all(AppColors.white),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled) ? AppColors.hint : AppColors.nileNavy,
        ),
        overlayColor: _all(AppColors.nileNavy.withValues(alpha: 0.08)),
        backgroundBuilder: _plain, // see navy()
      );

  /// Navy outline on white ("View plan", "Reject", "Sign in").
  static ButtonStyle outline(String lang, {double height = 54, double fontSize = 16, double hPad = 20}) =>
      _base(lang, height, fontSize, hPad).copyWith(
        backgroundColor: _all(AppColors.white),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled) ? AppColors.hint : AppColors.nileNavy,
        ),
        side: WidgetStateProperty.resolveWith(
          (s) => BorderSide(color: s.contains(WidgetState.disabled) ? AppColors.borderStrong : AppColors.nileNavy, width: 2),
        ),
        overlayColor: _all(AppColors.nileNavy.withValues(alpha: 0.08)),
      );

  /// Text button: lapis blue, bold ("Forgot password?", "Edit").
  static ButtonStyle link(String lang, {double fontSize = 13}) => ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled) ? AppColors.hint : AppColors.lapisBlue,
        ),
        textStyle: _all(AppTextStyles.body(lang, size: fontSize, weight: FontWeight.w800, color: AppColors.lapisBlue)),
        overlayColor: _all(AppColors.lapisBlue.withValues(alpha: 0.08)),
        padding: _all(const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
        minimumSize: _all(Size.zero),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: _all(_stadium),
      );
}
