import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typography: tall condensed headlines (Bebas Neue) for the poster look,
/// Inter for body text, and Cairo for Arabic (Bebas has no Arabic glyphs).
///
/// Use `AppTextStyles.poster(context)` for big uppercase screen titles like
/// "WHERE IN EGYPT NEXT?" and `Theme.of(context).textTheme` for everything else.
abstract final class AppTextStyles {
  static bool _isArabic(BuildContext context) =>
      Localizations.maybeLocaleOf(context)?.languageCode == 'ar';

  /// Big poster headline. Uppercase the string yourself.
  static TextStyle poster(BuildContext context, {double size = 34, Color? color}) {
    final c = color ?? AppColors.nileNavy;
    return _isArabic(context)
        ? GoogleFonts.cairo(fontSize: size * 0.8, fontWeight: FontWeight.w800, color: c, height: 1.1)
        : GoogleFonts.bebasNeue(fontSize: size, color: c, height: 1.0, letterSpacing: 0.5);
  }

  /// Text theme for a locale.
  static TextTheme textTheme(String languageCode) {
    final base = ThemeData.light().textTheme.apply(
          bodyColor: AppColors.ink,
          displayColor: AppColors.nileNavy,
        );
    final body = languageCode == 'ar'
        ? GoogleFonts.cairoTextTheme(base)
        : GoogleFonts.interTextTheme(base);
    final headlineFont = languageCode == 'ar' ? GoogleFonts.cairo : GoogleFonts.bebasNeue;
    return body.copyWith(
      displayLarge: headlineFont(textStyle: body.displayLarge, color: AppColors.nileNavy),
      displayMedium: headlineFont(textStyle: body.displayMedium, color: AppColors.nileNavy),
      displaySmall: headlineFont(textStyle: body.displaySmall, color: AppColors.nileNavy),
      headlineLarge: headlineFont(textStyle: body.headlineLarge, color: AppColors.nileNavy),
      headlineMedium: headlineFont(textStyle: body.headlineMedium, color: AppColors.nileNavy),
      headlineSmall: headlineFont(textStyle: body.headlineSmall, color: AppColors.nileNavy),
      titleLarge: body.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: AppColors.nileNavy),
    );
  }
}
