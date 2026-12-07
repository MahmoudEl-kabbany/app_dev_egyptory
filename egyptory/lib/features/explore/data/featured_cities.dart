import '../../../core/models/models.dart';

/// OWNER: Rana Ali. The cities in the Explore map's "Featured posters" strip.
///
/// The cities marked `featured` in their city document (Cairo, Alexandria,
/// Luxor, Aswan) keep their posters even before they have places, and every
/// city WITH places gets one too. Before, the strip read only the `featured`
/// flag, where Giza and Qena are false, so they had no poster.
///
/// These come first, in this order, when they are in the strip; then the
/// other featured cities by their `order`, then the rest by place count (most
/// first), then by id.
const List<String> pinnedPosterCities = ['cairo', 'giza', 'luxor', 'qena'];

/// The ids of the cities that get a poster, in strip order.
List<String> featuredCityIds(Map<String, int> placeCounts, List<City> cities) {
  final featured = [...cities.where((c) => c.featured)]..sort((a, b) => a.order.compareTo(b.order));
  final featuredIds = [for (final c in featured) c.id];
  final withPlaces = [for (final e in placeCounts.entries) if (e.value > 0) e.key];
  final shown = {...featuredIds, ...withPlaces};

  final pinned = [for (final id in pinnedPosterCities) if (shown.contains(id)) id];
  final otherFeatured = [for (final id in featuredIds) if (!pinnedPosterCities.contains(id)) id];
  final rest = [for (final id in withPlaces) if (!pinnedPosterCities.contains(id) && !featuredIds.contains(id)) id]
    ..sort((a, b) {
      final byCount = placeCounts[b]!.compareTo(placeCounts[a]!);
      return byCount != 0 ? byCount : a.compareTo(b);
    });
  return [...pinned, ...otherFeatured, ...rest];
}
