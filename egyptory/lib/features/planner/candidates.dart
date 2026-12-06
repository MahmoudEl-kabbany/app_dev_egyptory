import 'package:latlong2/latlong.dart';

import '../../core/firestore/converters.dart';
import '../../core/models/models.dart';
import '../../core/services/location_service.dart';

/// The most places offered to the picker.
const int maxCandidates = 14;

/// Meal places (restaurant or cafe, not featured) kept in the list when the
/// city has them, so a day can always have a meal.
const int minMealCandidates = 2;

/// Places farther than this (km, straight line) from the city centre are not
/// offered for a normal day plan: Esna is 55 km from Luxor.
const double maxDistanceFromCenterKm = 25;

/// Bonus for a place tagged `hidden-gems`, only when the group's tastes include
/// the `hidden-gems` slug. Without it the tag is just another tag.
const double hiddenGemBonus = 0.5;
const String hiddenGemTag = 'hidden-gems';

/// Which place tags satisfy each taste slug. The 15 slugs are the chips of the
/// trip form; place tags are a wider, looser vocabulary written by hand in the
/// seed, so several tags can mean the same taste (`temple` and `temples`,
/// `museum` and `museums`) and one slug can cover several tags.
///
/// Every slug also matches the tag with its own name. Tags that appear on no
/// slug (`free`, `indoor`, `local-favourite`, `lunch`, `west-bank`, `history`,
/// `jewish-heritage`) describe a place but are not tastes.
const Map<String, Set<String>> tasteTags = {
  'ancient-history': {'ancient-history', 'pharaonic', 'ptolemaic', 'pyramids', 'tombs', 'astronomy'},
  'islamic-history': {'islamic-history', 'islamic'},
  'coptic-history': {'coptic-history', 'coptic', 'old-cairo'},
  'fatimid': {'fatimid'},
  'temples': {'temples', 'temple'},
  'museums': {'museums', 'museum', 'art'},
  'street-food': {'street-food'},
  'hidden-gems': {'hidden-gems'},
  'bazaars': {'bazaars', 'shopping'},
  'sunsets': {'sunsets'},
  'nile': {'nile', 'corniche'},
  'photography': {'photography', 'sunrise', 'viewpoint'},
  'architecture': {'architecture'},
  'night': {'night'},
  'slow-pace': {'slow-pace'},
};

/// A place the picker may choose, with how well it fits the group.
class Candidate {
  const Candidate(this.place, this.score);

  final Place place;
  final double score;

  bool get isMeal => isMealPlace(place);
}

/// A restaurant or cafe.
bool isMealPlace(Place p) => p.type == PlaceType.restaurant || p.type == PlaceType.cafe;

/// Number of the group's taste slugs that [place] satisfies. A slug counts ONCE
/// per place (1 or 0), however many of its mapped tags the place carries: a
/// place tagged `pharaonic`, `tombs` and `ancient-history` is one match for the
/// `ancient-history` slug, not three.
int matchingTags(Place place, List<String> mergedTastes) {
  final tags = {for (final t in place.tags) t.trim().toLowerCase()};
  var matched = 0;
  for (final slug in {for (final t in mergedTastes) t.trim().toLowerCase()}) {
    final satisfying = {slug, ...?tasteTags[slug]};
    if (satisfying.any(tags.contains)) matched++;
  }
  return matched;
}

double scorePlace(Place place, List<String> mergedTastes) {
  final wantsGems = mergedTastes.any((t) => t.trim().toLowerCase() == hiddenGemTag);
  final isGem = place.tags.any((t) => t.trim().toLowerCase() == hiddenGemTag);
  final hidden = wantsGems && isGem ? hiddenGemBonus : 0.0;
  return matchingTags(place, mergedTastes) + hidden + place.ratingAvg / 10;
}

/// The places the day planner's picker may choose from. Pure code.
///
/// Removed first: places in [avoidPlaceIds], places closed all day on [day]'s
/// weekday, places whose longest opening window is shorter than their visit,
/// and FEATURED RESTAURANTS (those are only ever added by the featured rule,
/// never offered to the picker). Then scored, best first (ties by id), and cut
/// to [maxCandidates], keeping at least [minMealCandidates] meal places when
/// the city has them.
///
/// With a [cityCenter], places farther than [maxDistanceFromCenterKm] from it
/// are removed too; without one nothing is filtered by distance.
List<Candidate> buildCandidates({
  required List<Place> cityPlaces,
  required List<String> mergedTastes,
  required List<String> avoidPlaceIds,
  required DateTime day,
  LatLng? cityCenter,
}) {
  final avoid = avoidPlaceIds.toSet();
  final dayKey = OpeningHours.days[day.weekday - 1];
  final seen = <String>{};

  final all = <Candidate>[];
  for (final p in cityPlaces) {
    if (avoid.contains(p.id) || !seen.add(p.id)) continue;
    if (p.type == PlaceType.restaurant && p.featured) continue;
    if (cityCenter != null && Geo.meters(cityCenter, latLngFromGeo(p.location)) > maxDistanceFromCenterKm * 1000) continue;
    final windows = p.hours.week[dayKey] ?? const <OpenWindow>[];
    if (!windows.any((w) => w.close - w.open >= p.avgVisitMin)) continue; // closed, or never open long enough
    all.add(Candidate(p, scorePlace(p, mergedTastes)));
  }
  all.sort(_byScore);
  if (all.length <= maxCandidates) return all;

  final top = all.take(maxCandidates).toList();
  final meals = all.where((c) => c.isMeal).toList();
  final missing = (meals.length < minMealCandidates ? meals.length : minMealCandidates) - top.where((c) => c.isMeal).length;
  if (missing <= 0) return top;

  // Swap the lowest-ranked sights for the best meal places that missed the cut.
  final extra = meals.where((m) => !top.contains(m)).take(missing).toList();
  final sights = top.where((c) => !c.isMeal).toList();
  final drop = sights.reversed.take(extra.length).toSet();
  final result = [...top.where((c) => !drop.contains(c)), ...extra]..sort(_byScore);
  return result;
}

int _byScore(Candidate a, Candidate b) {
  final byScore = b.score.compareTo(a.score);
  return byScore != 0 ? byScore : a.place.id.compareTo(b.place.id);
}
