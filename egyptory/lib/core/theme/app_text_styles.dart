import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typography (`docs/DESIGN_SPEC.md`):
///  - Headlines: Bebas Neue (English), Reem Kufi (Arabic). Uppercase, tight.
///  - Body: Manrope (English), Cairo (Arabic).
///  - Small labels: 11px, uppercase, letter-spaced. Body 13 to 17.
///    Headlines 28 to 46, up to 84 on hero art.
///
/// Arabic never gets letter spacing (it would break the joined letters).
///
/// Use `AppTextStyles.poster(context)` for big screen titles and
/// `Theme.of(context).textTheme` for everything else.
abstract final class AppTextStyles {
  static bool isArabicCode(String languageCode) => languageCode == 'ar';

  /// Uppercases [text] for Latin languages only. Arabic has no case, and the
  /// transform must never touch it.
  static String upper(String languageCode, String text) => isArabicCode(languageCode) ? text : text.toUpperCase();

  /// Arabic-capable fallback for the Latin fonts (Bebas Neue, Manrope have no
  /// Arabic glyphs). Without it, Arabic text in a Latin style falls to a system
  /// font with the wrong shapes.
  static List<String> get _arabicFallback => [GoogleFonts.cairo().fontFamily!];

  static bool _isArabic(BuildContext context) =>
      Localizations.maybeLocaleOf(context)?.languageCode == 'ar';

  /// Big poster headline. Uppercase the string yourself (or use PosterTitle).
  static TextStyle poster(BuildContext context, {double size = 34, Color? color}) =>
      headline(_isArabic(context) ? 'ar' : 'en', size: size, color: color);

  /// Headline font for a language: Bebas Neue / Reem Kufi.
  static TextStyle headline(
    String languageCode, {
    double size = 34,
    Color? color,
    double? letterSpacing,
  }) {
    final c = color ?? AppColors.nileNavy;
    return isArabicCode(languageCode)
        // Reem Kufi is wider than Bebas, so it runs a little smaller.
        ? GoogleFonts.reemKufi(fontSize: size * 0.8, fontWeight: FontWeight.w700, color: c, height: 1.15, letterSpacing: 0)
        : GoogleFonts.bebasNeue(fontSize: size, color: c, height: 1.0, letterSpacing: letterSpacing ?? 1)
            .copyWith(fontFamilyFallback: _arabicFallback);
  }

  /// Body font for a language: Manrope / Cairo.
  static TextStyle body(
    String languageCode, {
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    final c = color ?? AppColors.ink;
    return isArabicCode(languageCode)
        ? GoogleFonts.cairo(fontSize: size, fontWeight: weight, color: c, height: height, letterSpacing: 0)
        : GoogleFonts.manrope(fontSize: size, fontWeight: weight, color: c, height: height, letterSpacing: letterSpacing)
            .copyWith(fontFamilyFallback: _arabicFallback);
  }

  /// Small uppercase label (11px, w800, letter-spaced 1.4). Uppercase the text
  /// yourself; Arabic ignores the casing and the spacing.
  static TextStyle label(String languageCode, {Color? color, double size = 11}) => body(
        languageCode,
        size: size,
        weight: FontWeight.w800,
        color: color ?? AppColors.inkMuted,
        letterSpacing: isArabicCode(languageCode) ? 0 : 1.4,
      );

  /// Text theme for a locale. Sizes follow the wireframes.
  static TextTheme textTheme(String languageCode) {
    TextStyle h(double size) => headline(languageCode, size: size);
    TextStyle b(double size, FontWeight w, {Color? color, double? height}) =>
        body(languageCode, size: size, weight: w, color: color, height: height);

    return TextTheme(
      displayLarge: h(56),
      displayMedium: h(46),
      displaySmall: h(40),
      headlineLarge: h(36),
      headlineMedium: h(28),
      headlineSmall: h(22),
      titleLarge: b(17, FontWeight.w800, color: AppColors.nileNavy),
      titleMedium: b(15, FontWeight.w800, color: AppColors.nileNavy),
      titleSmall: b(13, FontWeight.w800, color: AppColors.nileNavy),
      bodyLarge: b(15, FontWeight.w400, height: 1.4),
      bodyMedium: b(13, FontWeight.w400, height: 1.4),
      bodySmall: b(12, FontWeight.w400, color: AppColors.inkMuted, height: 1.35),
      labelLarge: b(14, FontWeight.w800, color: AppColors.nileNavy),
      labelMedium: b(12, FontWeight.w800, color: AppColors.nileNavy),
      labelSmall: label(languageCode),
    );
  }
}
