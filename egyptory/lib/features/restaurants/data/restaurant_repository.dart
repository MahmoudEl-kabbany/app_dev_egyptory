import '../../../core/firestore/db.dart';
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

  Future<void> save(Restaurant r) => _db.restaurants.doc(r.id).set(r);

  Stream<List<FeaturingRequest>> watchFeaturingRequests(String restaurantId) => _db
      .featuringRequests(restaurantId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((q) => q.docs.map((d) => d.data()).toList());

  Future<void> requestFeaturing(FeaturingRequest req) =>
      _db.featuringRequests(req.restaurantId).add(req);

  // TODO(magdy): listing editor, stats (plansThisWeek, pageTaps), reviews tab.
}
