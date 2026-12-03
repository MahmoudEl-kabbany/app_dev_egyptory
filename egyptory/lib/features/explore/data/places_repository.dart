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
