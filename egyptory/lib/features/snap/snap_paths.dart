import '../../core/router/routes.dart';

/// OWNER: Rana Ali. Paths under /snap (kept here so routes.dart, a shared
/// file, doesn't change).
abstract final class SnapPaths {
  /// Snap and Listen for one place (the place page's button).
  static String forPlace(String placeId) => '${AppRoutes.snap}?placeId=${Uri.encodeQueryComponent(placeId)}';

  /// The location map: pick where you are, or walk somewhere.
  static const location = '${AppRoutes.snap}/location';

  /// Developer tool: warm the narration cache for a place.
  static const warmCache = '${AppRoutes.snap}/warm';
}
