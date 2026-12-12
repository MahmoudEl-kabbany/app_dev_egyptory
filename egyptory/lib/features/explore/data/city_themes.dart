import '../../../core/models/models.dart';
import '../widgets/art/poster_art_kind.dart';

/// OWNER: Rana Ali. The "theme" circles and chips of the city hub, built from
/// the city's own places: nothing is configured per city.
///
/// A circle theme (Islamic, Coptic, Pharaonic, Nile) holds each place ONCE,
/// in its main theme ([primaryTheme]), so Luxor Temple (pharaonic, with a later
/// mosque inside) is not "Islamic" and the Mummification Museum (on the
/// corniche) is not "Nile". Hidden gems and Food are chips: plain tag filters
/// that sit on top of a circle.
enum CityTheme {
  islamic(
    tags: {'islamic', 'islamic-history', 'fatimid'},
    eras: {'islamic', 'fatimid'},
  ),
  coptic(
    tags: {'coptic', 'coptic-history'},
    eras: {'coptic'},
  ),
  pharaonic(
    tags: {'ancient-history', 'pharaonic', 'ptolemaic', 'pyramids', 'tombs', 'astronomy'},
    eras: {'pharaonic', 'old-kingdom', 'middle-kingdom', 'new-kingdom', 'ptolemaic'},
  ),
  nile(
    tags: {'nile', 'corniche', 'felucca'},
    eras: {},
  ),
  hiddenGems(
    tags: {hiddenGemTag},
    eras: {},
  ),
  food(
    tags: {'street-food'},
    eras: {},
  );

  const CityTheme({required this.tags, required this.eras});

  final Set<String> tags;
  final Set<String> eras;

  /// Hidden gems and Food are filter chips under "Places in `City`"; the rest are circles.
  bool get isChip => this == CityTheme.hiddenGems || this == CityTheme.food;

  /// Whether [place] is in this theme: its main theme for a circle, a tag for a chip.
  ///
  /// Food holds every restaurant and every street-food place, whatever its tags,
  /// so a restaurant can never be missing from it.
  bool matches(Place place) {
    if (!isChip) return primaryTheme(place) == this;
    if (this == CityTheme.food && place.type == PlaceType.restaurant) return true;
    return place.tags.any((t) => tags.contains(_norm(t)));
  }
}

/// Kinds of place an Islamic era alone can make "Islamic" (not a synagogue or
/// a church that dates from the Fatimid period).
const Set<PlaceType> _islamicByEraTypes = {PlaceType.mosque, PlaceType.monument, PlaceType.market, PlaceType.museum};

/// The ONE circle theme of a place, or null. First match wins:
///
/// 1. Coptic: a coptic tag or era.
/// 2. Islamic: an Islamic tag, or an Islamic / Fatimid MAIN era (the first one)
///    on a mosque, monument, market or museum.
/// 3. Pharaonic: an ancient tag or era.
/// 4. Nile: a nile / corniche / felucca tag.
///
/// A restaurant never has one, and a place that matches none is "other": it is
/// still listed when no filter is on.
CityTheme? primaryTheme(Place place) {
  // A restaurant is found under Food, not in a heritage circle (Khufu's, near
  // the Pyramids, is not "Pharaonic"; Nile Terrace is not "Nile").
  if (place.type == PlaceType.restaurant) return null;
  final tags = {for (final t in place.tags) _norm(t)};
  final eras = [for (final e in place.eras) _norm(e)];
  bool tagged(CityTheme t) => tags.any(t.tags.contains);
  if (tagged(CityTheme.coptic) || eras.any(CityTheme.coptic.eras.contains)) return CityTheme.coptic;
  final mainEra = eras.isEmpty ? null : eras.first;
  if (tagged(CityTheme.islamic) || (CityTheme.islamic.eras.contains(mainEra) && _islamicByEraTypes.contains(place.type))) {
    return CityTheme.islamic;
  }
  if (tagged(CityTheme.pharaonic) || eras.any(CityTheme.pharaonic.eras.contains)) return CityTheme.pharaonic;
  if (tagged(CityTheme.nile)) return CityTheme.nile;
  return null;
}

/// The tag a place carries to be called a "Hidden gem".
const String hiddenGemTag = 'hidden-gems';

/// The most theme circles the hub shows.
const int maxCityThemes = 4;

String _norm(String s) => s.trim().toLowerCase();

/// Whether [place] gets the "Hidden gem" chip.
bool isHiddenGem(Place place) => place.tags.any((t) => _norm(t) == hiddenGemTag);

/// The four circle themes, in the order every city shows them.
final List<CityTheme> circleThemes = [for (final t in CityTheme.values) if (!t.isChip) t];

/// The circle themes (not Hidden gems or Food) that have at least one place,
/// always in the same order in every city: Islamic, Coptic, Pharaonic, Nile.
List<CityTheme> themesFor(List<Place> places) =>
    [for (final t in CityTheme.values) if (!t.isChip && places.any(t.matches)) t].take(maxCityThemes).toList();

/// The chip themes (Hidden gems, Food) that at least one place has, in that order.
List<CityTheme> chipThemesFor(List<Place> places) =>
    [for (final t in CityTheme.values) if (t.isChip && places.any(t.matches)) t];

/// The chips worth showing while [circle] is selected (or none): only those with
/// at least one place inside the circle, so a chip never leads to an empty list.
List<CityTheme> chipThemesWithin(List<Place> places, CityTheme? circle) => chipThemesFor(filterForHub(places, circle: circle));

/// The filters after the user chooses [circle] (null = tapped the selected one
/// again, which clears it). A chip that would leave no place under the new
/// circle is dropped, so no tap ever leads to an empty list.
({CityTheme? circle, CityTheme? chip}) tapCircle(List<Place> places, {CityTheme? circle, CityTheme? chip}) {
  final keep = chip != null && filterForHub(places, circle: circle, chip: chip).isNotEmpty;
  return (circle: circle, chip: keep ? chip : null);
}

/// The places that match the selected circle and chip (either may be null; both must match).
List<Place> filterForHub(Iterable<Place> places, {CityTheme? circle, CityTheme? chip}) => [
      for (final p in places)
        if ((circle == null || circle.matches(p)) && (chip == null || chip.matches(p))) p,
    ];

/// The art inside a theme circle. Pharaonic shows a temple in temple cities
/// (Luxor, Qena) and pyramids elsewhere.
PosterArtKind artForTheme(CityTheme theme, String cityId) => switch (theme) {
      CityTheme.islamic => PosterArtKind.minaret,
      CityTheme.coptic => PosterArtKind.coptic,
      CityTheme.pharaonic => artForCity(cityId) == PosterArtKind.temple ? PosterArtKind.temple : PosterArtKind.pyramids,
      CityTheme.nile => PosterArtKind.nile,
      CityTheme.hiddenGems => PosterArtKind.pyramids,
      CityTheme.food => PosterArtKind.market,
    };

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
