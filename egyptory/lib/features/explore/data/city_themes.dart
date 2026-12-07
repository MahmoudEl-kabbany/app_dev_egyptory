import 'package:flutter/material.dart';

import '../../../core/models/models.dart';

/// OWNER: Rana Ali. The "theme" circles of the city hub, built from the city's
/// own places: nothing is configured per city.
///
/// A theme is a family of place tags and eras (the seed's vocabulary is loose:
/// `islamic`, `islamic-history` and `fatimid` all mean "Islamic"). A place is
/// in a theme when it carries one of the theme's tags or eras.
enum CityTheme {
  islamic(
    icon: Icons.mosque_outlined,
    tags: {'islamic', 'islamic-history', 'fatimid'},
    eras: {'islamic', 'fatimid'},
  ),
  coptic(
    icon: Icons.church_outlined,
    tags: {'coptic', 'coptic-history', 'old-cairo'},
    eras: {'coptic'},
  ),
  pharaonic(
    icon: Icons.account_balance_outlined,
    tags: {'ancient-history', 'pharaonic', 'ptolemaic', 'pyramids', 'tombs', 'astronomy'},
    eras: {'pharaonic', 'old-kingdom', 'middle-kingdom', 'new-kingdom', 'ptolemaic'},
  ),
  nile(
    icon: Icons.sailing_outlined,
    tags: {'nile', 'corniche'},
    eras: {},
  ),
  hiddenGems(
    icon: Icons.diamond_outlined,
    tags: {hiddenGemTag},
    eras: {},
  ),
  food(
    icon: Icons.restaurant_outlined,
    tags: {'street-food'},
    eras: {},
  );

  const CityTheme({required this.icon, required this.tags, required this.eras});

  final IconData icon;
  final Set<String> tags;
  final Set<String> eras;

  /// Whether [place] belongs to this theme.
  bool matches(Place place) =>
      place.tags.any((t) => tags.contains(_norm(t))) || place.eras.any((e) => eras.contains(_norm(e)));
}

/// The tag a place carries to be called a "Hidden gem".
const String hiddenGemTag = 'hidden-gems';

/// The most theme circles the hub shows.
const int maxCityThemes = 4;

String _norm(String s) => s.trim().toLowerCase();

/// Whether [place] gets the "Hidden gem" chip.
bool isHiddenGem(Place place) => place.tags.any((t) => _norm(t) == hiddenGemTag);

/// The themes that have at least one place, the most places first (ties in the
/// order of [CityTheme]), at most [maxCityThemes].
List<CityTheme> themesFor(List<Place> places) {
  final counts = {for (final t in CityTheme.values) t: places.where(t.matches).length};
  final themes = [for (final t in CityTheme.values) if (counts[t]! > 0) t];
  // List.sort is not stable, so break ties by the enum order explicitly.
  themes.sort((a, b) {
    final byCount = counts[b]!.compareTo(counts[a]!);
    return byCount != 0 ? byCount : a.index.compareTo(b.index);
  });
  return themes.take(maxCityThemes).toList();
}

/// Featured first, then the best rated, then by name.
List<Place> orderForHub(Iterable<Place> places) => [...places]
  ..sort((a, b) {
    if (a.featured != b.featured) return a.featured ? -1 : 1;
    final byRating = b.ratingAvg.compareTo(a.ratingAvg);
    if (byRating != 0) return byRating;
    final byName = a.nameEn.toLowerCase().compareTo(b.nameEn.toLowerCase());
    return byName != 0 ? byName : a.id.compareTo(b.id);
  });

/// Where a place stands right now.
enum OpenStatus { openNow, closedNow, closedToday }

/// "Open now" when [now] is inside an opening window; "Closed today" when the
/// place has no hours at all for today's weekday; otherwise "Closed now" (it
/// opens or opened earlier or later today).
OpenStatus openStatus(Place place, DateTime now) {
  if (place.hours.isOpenAt(now)) return OpenStatus.openNow;
  final today = place.hours.week[OpeningHours.days[now.weekday - 1]] ?? const <OpenWindow>[];
  return today.isEmpty ? OpenStatus.closedToday : OpenStatus.closedNow;
}

/// The icon of a place type (the thumbnail on the hub's place cards).
IconData iconForPlaceType(PlaceType type) => switch (type) {
      PlaceType.monument => Icons.account_balance_outlined,
      PlaceType.museum => Icons.museum_outlined,
      PlaceType.mosque => Icons.mosque_outlined,
      PlaceType.church => Icons.church_outlined,
      PlaceType.temple => Icons.account_balance_outlined,
      PlaceType.market => Icons.storefront_outlined,
      PlaceType.nature => Icons.park_outlined,
      PlaceType.viewpoint => Icons.landscape_outlined,
      PlaceType.restaurant => Icons.restaurant_outlined,
      PlaceType.cafe => Icons.local_cafe_outlined,
      PlaceType.other => Icons.place_outlined,
    };
