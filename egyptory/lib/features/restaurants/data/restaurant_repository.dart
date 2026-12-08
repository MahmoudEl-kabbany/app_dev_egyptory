import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../../../core/firestore/db.dart';
import '../../../core/firestore/firestore_paths.dart';
import '../../../core/models/models.dart';

/// OWNER: Mahmoud Magdy. Restaurant listings and featuring requests.
///
/// Featuring rules (proposal 2D): the AI planner (Rana) only adds a featured
/// restaurant when it fits route, hours and tastes; it's always labelled
/// "Featured"; premium trips (`trip.noFeatured`) never get one. The planner
/// reads `places.featured`. Keep it in sync when a featuring period
/// starts/ends (a Cloud Function or the approval flow).
class RestaurantRepository {
  RestaurantRepository(this._db);

  final Db _db;

  Stream<List<Restaurant>> watchOwnedBy(String ownerUid) => _db.restaurants
      .where('ownerId', isEqualTo: ownerUid)
      .snapshots()
      .map((q) => q.docs.map((d) => d.data()).toList());

  Future<void> save(Restaurant r) async {
    if (r.id.trim().isEmpty ||
        r.ownerId.trim().isEmpty ||
        r.placeId.trim().isEmpty) {
      throw ArgumentError('Restaurant, owner, and Place IDs are required');
    }
    final validationError = validateRestaurantListing(r);
    if (validationError != null) {
      throw ArgumentError('Invalid restaurant listing: $validationError');
    }
    if (!r.placeId.startsWith('restaurant-') && r.id != 'nile-terrace') {
      throw ArgumentError(
        'New restaurant listings must use a stable restaurant-<id> Place ID',
      );
    }
    final ref = _db.restaurants.doc(r.id);
    final existing = await ref.get();
    if (existing.exists) {
      final current = existing.data()!;
      if (current.ownerId != r.ownerId || current.placeId != r.placeId) {
        throw StateError('Restaurant ownership and Place ID are immutable');
      }
    }
    await _db.raw
        .doc('${Col.restaurants}/${r.id}')
        .set(r.toOwnerMap(), SetOptions(merge: true));
  }

  Stream<List<FeaturingRequest>> watchFeaturingRequests(String restaurantId) =>
      _db
          .featuringRequests(restaurantId)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((q) => q.docs.map((d) => d.data()).toList());

  Future<void> requestFeaturing(FeaturingRequest req) async {
    if (req.id.trim().isEmpty) {
      throw ArgumentError('A request ID is required for safe retries');
    }
    await FirebaseFunctions.instanceFor(region: 'europe-west1')
        .httpsCallable('requestFeaturing')
        .call({
          'restaurantId': req.restaurantId,
          'requestId': req.id,
          'periodDays': req.periodDays,
          'slots': req.slots.map((slot) => slot.name).toList(),
          'familyTrips': req.familyTrips,
        });
  }
}

String? validateRestaurantListing(Restaurant restaurant) {
  if (restaurant.nameEn.trim().isEmpty || restaurant.name.trim().isEmpty) {
    return 'name';
  }
  if (restaurant.nameAr.trim().isEmpty) {
    return 'nameAr';
  }
  if (restaurant.cityId.trim().isEmpty) {
    return 'city';
  }
  final location = restaurant.location;
  if (location == null ||
      location.latitude < -90 ||
      location.latitude > 90 ||
      location.longitude < -180 ||
      location.longitude > 180) {
    return 'location';
  }
  final windows = restaurant.openingHours.week.values.expand((day) => day);
  if (!windows.any(
    (window) =>
        window.open >= 0 && window.close <= 1440 && window.open < window.close,
  )) {
    return 'hours';
  }
  if (windows.any(
    (window) =>
        window.open < 0 || window.close > 1440 || window.open >= window.close,
  )) {
    return 'hours';
  }
  if (restaurant.avgVisitMin <= 0) {
    return 'visitDuration';
  }
  return null;
}
