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
