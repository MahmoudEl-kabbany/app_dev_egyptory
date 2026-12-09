/// Single source of truth for every Firestore collection name.
///
/// Never type a collection name as a string literal in a feature. Use
/// `Col.trips`, `Col.stops` etc., or the typed references in `db.dart`.
/// The same names are mirrored in `firestore.rules` and
/// `functions/src/paths.ts`, so keep all three in sync.
abstract final class Col {
  // Accounts (Magdy)
  static const users = 'users'; // private profile, owner only
  static const publicProfiles =
      'publicProfiles'; // only the fields the user shares

  // Places (Rana: data + fact cards)
  static const cities = 'cities';
  static const places = 'places';
  static const subElements = 'subElements'; // places/{placeId}/subElements

  // Trips (Ashraf)
  static const trips = 'trips';
  static const members = 'members'; // trips/{tripId}/members
  static const days = 'days'; // trips/{tripId}/days
  static const stops = 'stops'; // trips/{tripId}/stops
  static const votes = 'votes'; // trips/{tripId}/votes
  static const joinRequests = 'joinRequests'; // trips/{tripId}/joinRequests
  static const inviteCodes = 'inviteCodes';
  static const photos = 'photos'; // Egyptures album

  // Reviews, restaurants, safety (Magdy)
  static const reviews = 'reviews';
  static const tips = 'tips';
  static const restaurants = 'restaurants';
  static const featuringRequests =
      'featuringRequests'; // restaurants/{id}/featuringRequests
  static const restaurantPlanMarkers = 'restaurantPlanMarkers';
  static const restaurantPageTapMarkers = 'restaurantPageTapMarkers';
  static const visits = 'visits';
  static const checkIns = 'checkIns';
  static const reports = 'reports';
  static const blocks = 'blocks';
  static const moderationEvents = 'moderationEvents';

  // AI caches and logs (Rana)
  static const narrations = 'narrations';
  static const reviewSummaries = 'reviewSummaries';
  static const corrections = 'corrections';
  static const aiUsage = 'aiUsage';
}

/// Deterministic document IDs. Use them so writes are idempotent and rules
/// can check existence cheaply.
abstract final class DocIds {
  /// One vote per user per stop.
  static String vote(String stopId, String uid) => '${stopId}_$uid';

  /// Check-in marker: one per user per place (latest wins). Security rules
  /// check `exists(checkIns/uid_placeId)` to allow reviews.
  static String checkIn(String uid, String placeId) => '${uid}_$placeId';

  /// Blocker blocks blocked.
  static String block(String blockerUid, String blockedUid) =>
      '${blockerUid}_$blockedUid';

  /// One report per reporter and target.
  static String report(String reporterUid, String targetId) =>
      '${reporterUid}_$targetId';

  /// Cached narration for a sub-element in a language at a depth (short|deep).
  static String narration(String subElementId, String lang, String depth) =>
      '${subElementId}_${lang}_$depth';

  /// Cached nationality review summary.
  static String reviewSummary(
    String placeId,
    String nationality,
    String lang,
  ) => '${placeId}_${nationality}_$lang';

  /// Per-user per-day AI usage counter, e.g. `uid_20261203`.
  static String aiUsage(String uid, DateTime day) {
    final d =
        '${day.year}${day.month.toString().padLeft(2, '0')}${day.day.toString().padLeft(2, '0')}';
    return '${uid}_$d';
  }
}

/// Storage paths (mirrored in storage.rules).
abstract final class StoragePaths {
  static String profilePhoto(String uid, {String? revision}) => revision == null
      ? 'users/$uid/profile.jpg'
      : 'users/$uid/profile-$revision.jpg';
  static String tripPhoto(String tripId, String photoId) =>
      'trips/$tripId/photos/$photoId.jpg';
  static String snapUpload(String uid, String id) => 'snaps/$uid/$id.jpg';
}
