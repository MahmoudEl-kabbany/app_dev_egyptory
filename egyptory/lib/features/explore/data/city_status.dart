/// OWNER: Rana Ali. How a city looks on the Egypt map.
///
/// Nothing here is hard-coded per city: the three inputs come from the app's
/// data.
///   explored    = the user's unlocked cities (CheckInService.watchUnlockedCityIds)
///   available   = the city has at least one place (PlacesRepository.availableCityIds)
///   coming soon = everything else
enum CityStatus { explored, available, comingSoon }

/// Explored wins over available: a city the user has unlocked is explored even
/// if its places were removed later.
CityStatus resolveCityStatus(String cityId, {required Set<String> explored, required Set<String> available}) {
  if (explored.contains(cityId)) return CityStatus.explored;
  if (available.contains(cityId)) return CityStatus.available;
  return CityStatus.comingSoon;
}

/// Status of every id in [cityIds].
Map<String, CityStatus> resolveCityStatuses(
  Iterable<String> cityIds, {
  required Set<String> explored,
  required Set<String> available,
}) =>
    {for (final id in cityIds) id: resolveCityStatus(id, explored: explored, available: available)};

/// How many of [cityIds] are explored ("3 of 27 explored").
int exploredCount(Iterable<String> cityIds, Set<String> explored) => cityIds.where(explored.contains).length;
