import 'package:latlong2/latlong.dart';

import '../../../core/firestore/converters.dart';
import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';
import '../../../core/services/location_service.dart';

/// OWNER: Rana Ali. Read access to cities, places and sub-elements (fact
/// cards). Place data is seeded by functions/scripts/seed.ts; clients never
/// write places.
///
/// Used by everyone: Ashraf (trip city, stop names), Magdy (reviews,
/// check-ins), Rana (map, planner, Snap and Listen).
class PlacesRepository {
  PlacesRepository(this._db);

  final Db _db;

  Stream<List<City>> watchCities() =>
      _db.cities.orderBy('order').snapshots().map((q) => q.docs.map((d) => d.data()).toList());

  Future<City?> getCity(String cityId) async => (await _db.cities.doc(cityId).get()).data();

  Stream<List<Place>> watchPlacesInCity(String cityId) => _db.places
      .where('cityId', isEqualTo: cityId)
      .snapshots()
      .map((q) => q.docs.map((d) => d.data()).toList());

  Future<List<Place>> getPlacesInCity(String cityId) async =>
      (await _db.places.where('cityId', isEqualTo: cityId).get()).docs.map((d) => d.data()).toList();

  /// The `restaurants/` docs of a city: the planner reads `featuredSlots` from
  /// them for featured restaurants. Readable by any signed-in user.
  Future<List<Restaurant>> getRestaurantsInCity(String cityId) async =>
      (await _db.restaurants.where('cityId', isEqualTo: cityId).get()).docs.map((d) => d.data()).toList();

  Future<Map<String, int>>? _placeCounts;

  /// How many places each city has (cities without places are absent). Read
  /// once and cached: places are seeded, not written by clients. Pass
  /// [refresh] to read again (pull to refresh, after a re-seed).
  Future<Map<String, int>> placeCountsByCity({bool refresh = false}) {
    if (refresh) _placeCounts = null;
    final load = _placeCounts ??= _db.places.get().then((q) {
      final counts = <String, int>{};
      for (final d in q.docs) {
        final id = d.data().cityId;
        counts[id] = (counts[id] ?? 0) + 1;
      }
      return counts;
    });
    // A failed read must not be cached, or the map would stay empty until restart.
    load.catchError((Object _) {
      if (identical(_placeCounts, load)) _placeCounts = null;
      return <String, int>{};
    });
    return load;
  }

  /// Ids of the cities that have at least one place ("available" on the Egypt
  /// map). Same cached read as [placeCountsByCity].
  Future<Set<String>> availableCityIds({bool refresh = false}) async =>
      (await placeCountsByCity(refresh: refresh)).keys.toSet();

  Future<Place?> getPlace(String placeId) async => (await _db.place(placeId).get()).data();

  Stream<Place?> watchPlace(String placeId) => _db.place(placeId).snapshots().map((s) => s.data());

  Future<List<SubElement>> getSubElements(String placeId) async =>
      (await _db.subElements(placeId).get()).docs.map((d) => d.data()).toList();

  Future<SubElement?> getSubElement(String placeId, String subId) async =>
      (await _db.subElements(placeId).doc(subId).get()).data();

  Future<List<Place>>? _allPlaces;

  /// Every place in every city (29 in the seed). Read once and cached like
  /// [placeCountsByCity]; a failed read is not cached.
  Future<List<Place>> getAllPlaces() {
    final load = _allPlaces ??= _db.places.get().then((q) => q.docs.map((d) => d.data()).toList());
    load.catchError((Object _) {
      if (identical(_allPlaces, load)) _allPlaces = null;
      return <Place>[];
    });
    return load;
  }

  Future<List<City>>? _cities;

  /// Every city, read once and cached (names for search results).
  Future<List<City>> getCities() {
    final load = _cities ??= _db.cities.get().then((q) => q.docs.map((d) => d.data()).toList());
    load.catchError((Object _) {
      if (identical(_cities, load)) _cities = null;
      return <City>[];
    });
    return load;
  }

  Future<Map<String, int>>? _subCounts;

  /// How many sub-elements each place has (places without any are absent).
  /// One read per place, done once and cached: sub-elements change only when
  /// the seed is re-run.
  Future<Map<String, int>> subElementCounts() {
    final load = _subCounts ??= getAllPlaces().then((places) async {
      final counts = await Future.wait(places.map((p) async => (p.id, (await _db.subElements(p.id).get()).size)));
      return {for (final (id, n) in counts) if (n > 0) id: n};
    });
    load.catchError((Object _) {
      if (identical(_subCounts, load)) _subCounts = null;
      return <String, int>{};
    });
    return load;
  }

  /// Every place with its distance from [here], nearest first, in any city.
  /// Snap and Listen uses it when it starts from a position, not a city.
  Future<List<(Place, double)>> placesByDistance(LatLng here) async => [
        for (final p in await getAllPlaces()) (p, Geo.meters(here, latLngFromGeo(p.location))),
      ]..sort((a, b) => a.$2.compareTo(b.$2));

  /// Places within [radiusMeters] of [here], nearest first. Snap and Listen
  /// step 1: "GPS narrows the candidates to the few sites within a few
  /// hundred meters". Filtered in code (per-city lists are small).
  Future<List<Place>> nearby(LatLng here, String cityId, {double radiusMeters = 400}) async {
    final all = await getPlacesInCity(cityId);
    final withDist = [
      for (final p in all) (p, Geo.meters(here, latLngFromGeo(p.location))),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return [for (final (p, d) in withDist) if (d <= radiusMeters) p];
  }
}
