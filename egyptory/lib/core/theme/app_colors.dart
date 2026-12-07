import 'package:flutter/material.dart';

/// Egyptory palette. Source of truth: `docs/DESIGN_SPEC.md` and the wireframe
/// sources (`docs/wireframe_sources/*.dc.html`). Where the spec and the
/// Implementation Guide disagree, the spec wins.
///
/// Never hard-code a Color in a feature. Use these tokens or
/// `Theme.of(context).colorScheme` so the three modules look like one product.
abstract final class AppColors {
  // ---- Brand ----------------------------------------------------------------
  /// Primary text, headers, outline buttons.
  static const Color nileNavy = Color(0xFF0B2A5B);

  /// Links, secondary accents.
  static const Color lapisBlue = Color(0xFF1F4FBF);

  /// Primary buttons, camera button, highlights.
  static const Color sunGold = Color(0xFFFFC72C);

  /// Gold text/borders, stars, and the bottom edge of gold buttons.
  static const Color deepGold = Color(0xFFE0A100);

  static const Color white = Color(0xFFFFFFFF);

  // ---- Fills ------------------------------------------------------------------
  /// "Sky tint": chips, soft panels, inputs on soft surfaces.
  static const Color skyTint = Color(0xFFE8F0FF);

  /// Legacy name for [skyTint]; same value.
  static const Color lapisTint = skyTint;

  /// Selected option card background (Onboarding role card).
  static const Color goldTint = Color(0xFFFFF8DE);

  /// Light gold fill (moon, pressed gold buttons).
  static const Color goldLight = Color(0xFFFFE9A0);

  /// Mid gold used in illustrations (columns, pressed state).
  static const Color goldMid = Color(0xFFF2C14E);

  /// Mid navy used in illustrations.
  static const Color midNavy = Color(0xFF123775);

  static const Color sand = Color(0xFFF7F3EA);

  // ---- Text -------------------------------------------------------------------
  static const Color ink = Color(0xFF0A1730);
  static const Color inkMuted = Color(0xFF5A6B8C);

  /// Placeholder / hint text in fields.
  static const Color hint = Color(0xFF9AA7C2);

  // ---- Lines ------------------------------------------------------------------
  /// Hairlines and card borders (1px).
  static const Color divider = Color(0xFFE3E9F4);

  /// Input and option-card borders (1.5px), dashed "locked" borders.
  static const Color borderStrong = Color(0xFFC9D8F5);

  /// Bottom-sheet drag handle.
  static const Color handle = Color(0xFFD5DDEC);

  // ---- Semantic ---------------------------------------------------------------
  static const Color success = Color(0xFF1F9D63);
  static const Color danger = Color(0xFFD64545);
  static const Color warning = Color(0xFFE59A1A);

  /// "Featured" label on restaurants (always visible, proposal section 2D).
  static const Color featured = sunGold;

  /// Gold fill for places/cities the user has verified-visited.
  static const Color visitedGold = sunGold;
}
