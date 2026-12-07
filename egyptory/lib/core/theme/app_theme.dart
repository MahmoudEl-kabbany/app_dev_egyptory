import 'package:flutter/material.dart';

import 'app_button_styles.dart';
import 'app_colors.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

// AppSpacing and AppRadius moved to their own files. Re-exported here so every
// existing `import '.../core/theme/app_theme.dart'` keeps working.
export 'app_radius.dart';
export 'app_spacing.dart';

/// The single app theme. Owned by Rana (design). Others should not edit it;
/// ask for a token instead. Values come from `docs/DESIGN_SPEC.md` and the
/// wireframe sources. Nothing in the app should fall back to the default
/// Material look.
abstract final class AppTheme {
  static ThemeData light(String languageCode) {
    final textTheme = AppTextStyles.textTheme(languageCode);
    TextStyle body(double size, FontWeight w, {Color? color}) =>
        AppTextStyles.body(languageCode, size: size, weight: w, color: color);

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.lapisBlue,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.lapisBlue,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.skyTint,
      onPrimaryContainer: AppColors.nileNavy,
      secondary: AppColors.sunGold,
      onSecondary: AppColors.nileNavy,
      secondaryContainer: AppColors.goldLight,
      onSecondaryContainer: AppColors.nileNavy,
      tertiary: AppColors.nileNavy,
      onTertiary: AppColors.white,
      surface: AppColors.white,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.inkMuted,
      surfaceTint: Colors.transparent,
      surfaceContainerLowest: AppColors.white,
      surfaceContainerLow: AppColors.white,
      surfaceContainer: AppColors.skyTint,
      surfaceContainerHigh: AppColors.skyTint,
      surfaceContainerHighest: AppColors.skyTint,
      outline: AppColors.borderStrong,
      outlineVariant: AppColors.divider,
      error: AppColors.danger,
      onError: AppColors.white,
    );

    final stadium = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.chip));

    OutlineInputBorder inputBorder(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide(color: color, width: 1.5),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.white,
      canvasColor: AppColors.white,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      splashColor: AppColors.lapisBlue.withValues(alpha: 0.08),
      highlightColor: Colors.transparent,
      dividerColor: AppColors.divider,
      iconTheme: const IconThemeData(color: AppColors.nileNavy),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.lapisBlue,
        selectionColor: AppColors.lapisBlue.withValues(alpha: 0.2),
        selectionHandleColor: AppColors.lapisBlue,
      ),

      // ---- App bar ----------------------------------------------------------
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.nileNavy,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.headline(languageCode, size: 28),
        iconTheme: const IconThemeData(color: AppColors.nileNavy),
      ),

      // ---- Cards ------------------------------------------------------------
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: const BorderSide(color: AppColors.divider),
        ),
      ),

      // ---- Chips ------------------------------------------------------------
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.skyTint,
        selectedColor: AppColors.sunGold,
        disabledColor: AppColors.divider,
        labelStyle: body(12, FontWeight.w800, color: AppColors.nileNavy),
        secondaryLabelStyle: body(12, FontWeight.w800, color: AppColors.nileNavy),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        side: BorderSide.none,
        showCheckmark: false,
        shape: stadium,
      ),

      // ---- Buttons ----------------------------------------------------------
      filledButtonTheme: FilledButtonThemeData(style: AppButtonStyles.gold(languageCode)),
      elevatedButtonTheme: ElevatedButtonThemeData(style: AppButtonStyles.gold(languageCode)),
      outlinedButtonTheme: OutlinedButtonThemeData(style: AppButtonStyles.outline(languageCode)),
      textButtonTheme: TextButtonThemeData(style: AppButtonStyles.link(languageCode)),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: AppColors.nileNavy),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.sunGold,
        foregroundColor: AppColors.nileNavy,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: CircleBorder(),
      ),

      // ---- Inputs: 52px, radius 16, 1.5px #C9D8F5, leading icon ---------------
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        isDense: false,
        constraints: const BoxConstraints(minHeight: 52),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        hintStyle: body(15, FontWeight.w600, color: AppColors.hint),
        labelStyle: body(15, FontWeight.w600, color: AppColors.inkMuted),
        floatingLabelStyle: body(12, FontWeight.w800, color: AppColors.lapisBlue),
        helperStyle: body(12, FontWeight.w600, color: AppColors.inkMuted),
        errorStyle: body(12, FontWeight.w600, color: AppColors.danger),
        errorMaxLines: 3,
        prefixIconColor: AppColors.lapisBlue,
        suffixIconColor: AppColors.lapisBlue,
        border: inputBorder(AppColors.borderStrong),
        enabledBorder: inputBorder(AppColors.borderStrong),
        disabledBorder: inputBorder(AppColors.divider),
        focusedBorder: inputBorder(AppColors.lapisBlue),
        errorBorder: inputBorder(AppColors.danger),
        focusedErrorBorder: inputBorder(AppColors.danger),
      ),

      // ---- Navigation bar (traveler shell) -----------------------------------
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        height: 72,
        indicatorColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 24,
            color: s.contains(WidgetState.selected) ? AppColors.lapisBlue : AppColors.inkMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? body(11, FontWeight.w800, color: AppColors.lapisBlue)
              : body(11, FontWeight.w600, color: AppColors.inkMuted),
        ),
      ),

      // ---- Tabs: 3px gold underline, 1px hairline ----------------------------
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.nileNavy,
        unselectedLabelColor: AppColors.inkMuted,
        labelStyle: body(13, FontWeight.w800),
        unselectedLabelStyle: body(13, FontWeight.w600),
        indicator: const UnderlineTabIndicator(borderSide: BorderSide(color: AppColors.sunGold, width: 3)),
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: AppColors.divider,
        dividerHeight: 1,
        overlayColor: WidgetStatePropertyAll(AppColors.lapisBlue.withValues(alpha: 0.06)),
      ),

      dividerTheme: const DividerThemeData(color: AppColors.divider, thickness: 1, space: 1),

      // ---- Switch: lapis track, white thumb ----------------------------------
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(AppColors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.lapisBlue : AppColors.borderStrong,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.sunGold : AppColors.white,
        ),
        checkColor: const WidgetStatePropertyAll(AppColors.nileNavy),
        side: const BorderSide(color: AppColors.nileNavy, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      radioTheme: const RadioThemeData(
        fillColor: WidgetStatePropertyAll(AppColors.nileNavy),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.lapisBlue,
        linearTrackColor: AppColors.skyTint,
        circularTrackColor: Colors.transparent,
        linearMinHeight: 8,
      ),

      // ---- Overlays ---------------------------------------------------------
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.nileNavy,
        contentTextStyle: body(13, FontWeight.w700, color: AppColors.white),
        actionTextColor: AppColors.sunGold,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.input)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.hero)),
        titleTextStyle: AppTextStyles.headline(languageCode, size: 28),
        contentTextStyle: body(14, FontWeight.w400, color: AppColors.inkMuted),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.white,
        modalBackgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: AppColors.handle,
        dragHandleSize: Size(44, 5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusDirectional.vertical(top: Radius.circular(AppRadius.sheet)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
        textStyle: body(14, FontWeight.w700, color: AppColors.nileNavy),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: AppColors.nileNavy, borderRadius: BorderRadius.circular(AppRadius.tag)),
        textStyle: body(12, FontWeight.w700, color: AppColors.white),
      ),

      // ---- List tiles ---------------------------------------------------------
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
        iconColor: AppColors.lapisBlue,
        textColor: AppColors.nileNavy,
        titleTextStyle: body(14, FontWeight.w800, color: AppColors.nileNavy),
        subtitleTextStyle: body(12, FontWeight.w400, color: AppColors.inkMuted),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      ),
    );
  }
}
