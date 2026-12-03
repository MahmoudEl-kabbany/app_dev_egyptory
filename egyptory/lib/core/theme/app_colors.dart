import 'package:flutter/material.dart';

/// Egyptory palette: "poster-and-postcard look in Nile navy, lapis blue and
/// sun gold on white" (proposal section 6).
///
/// Never hard-code a Color in a feature. Use these tokens or
/// `Theme.of(context).colorScheme` so the three modules look like one product.
abstract final class AppColors {
  // Brand
  static const Color nileNavy = Color(0xFF0E2A5C);
  static const Color lapisBlue = Color(0xFF2453D3);
  static const Color sunGold = Color(0xFFFFC52E);
  static const Color white = Color(0xFFFFFFFF);

  // Tints used for cards, chips and map water
  static const Color lapisTint = Color(0xFFE6EDFC);
  static const Color goldTint = Color(0xFFFFF3CC);
  static const Color sand = Color(0xFFF7F3EA);

  // Text
  static const Color ink = Color(0xFF0E1B33);
  static const Color inkMuted = Color(0xFF5B6680);
  static const Color divider = Color(0xFFDDE3EF);

  // Semantic
  static const Color success = Color(0xFF1F9D63);
  static const Color danger = Color(0xFFD64545);
  static const Color warning = Color(0xFFE59A1A);

  /// "Featured" label on restaurants (always visible, proposal section 2D).
  static const Color featured = sunGold;

  /// Gold fill for places/cities the user has verified-visited (the map that
  /// "fills with gold").
  static const Color visitedGold = sunGold;
}
