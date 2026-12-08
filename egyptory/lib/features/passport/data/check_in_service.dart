import 'package:cloud_functions/cloud_functions.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';

import '../../../core/firestore/converters.dart';
import '../../../core/firestore/db.dart';
import '../../../core/firestore/firestore_paths.dart';
import '../../../core/models/models.dart';

/// CONTRACT, provided by Mahmoud Magdy (check-ins and passport).
/// Consumed by Rana (gold places/cities on the Egypt map) and by review gating.
///
/// Don't change these signatures without telling the team; add new methods
/// instead.
abstract class CheckInService {
  /// Has [uid] a verified check-in at [placeId]?
  Future<bool> hasVerifiedVisit(String uid, {String? placeId, String? cityId});

  /// Place IDs the user has verified-visited (map fills with gold).
  Stream<Set<String>> watchVisitedPlaceIds(String uid);

  /// City IDs the user has unlocked (passport stamps, "3 of 27 explored").
  Stream<Set<String>> watchUnlockedCityIds(String uid);

  /// Creates a check-in if [position] is within [radiusMeters] of the place.
  /// Returns the check-in (verified or not).
  Future<CheckIn> checkIn({
    required String uid,
    required Place place,
    required LatLng position,
    String? tripId,
    bool simulated = false,
    double radiusMeters = 250,
  });
}

/// Reads durable visit proofs and submits verified attempts through the server.
class FirestoreCheckInService implements CheckInService {
  FirestoreCheckInService(this._db);

  final Db _db;

  @override
  Future<bool> hasVerifiedVisit(String uid, {String? placeId, String? cityId}) async {
    var q = _db.checkIns.where('uid', isEqualTo: uid).where('verified', isEqualTo: true);
    if (placeId != null) q = q.where('placeId', isEqualTo: placeId);
    if (cityId != null) q = q.where('cityId', isEqualTo: cityId);
    final snap = await q.limit(1).get();
    return snap.docs.isNotEmpty;
  }

  Stream<List<CheckIn>> _verified(String uid) => _db.checkIns
      .where('uid', isEqualTo: uid)
      .where('verified', isEqualTo: true)
      .snapshots()
      .map((s) => s.docs.map((d) => d.data()).toList());

  @override
  Stream<Set<String>> watchVisitedPlaceIds(String uid) => _verified(uid).map((l) => l.map((c) => c.placeId).toSet());

  @override
  Stream<Set<String>> watchUnlockedCityIds(String uid) => _verified(uid).map((l) => l.map((c) => c.cityId).toSet());

  @override
  Future<CheckIn> checkIn({
    required String uid,
    required Place place,
    required LatLng position,
    String? tripId,
    bool simulated = false,
    double radiusMeters = 250,
  }) async {
    return checkInAttempt(
      uid: uid,
      place: place,
      position: position,
      tripId: tripId,
      simulated: simulated,
      radiusMeters: radiusMeters,
      attemptId: const Uuid().v4(),
    );
  }

  Future<CheckIn> checkInAttempt({
    required String uid,
    required Place place,
    required LatLng position,
    required String attemptId,
    String? tripId,
    bool simulated = false,
    double radiusMeters = 250,
  }) async {
    final response = await FirebaseFunctions.instanceFor(region: 'europe-west1')
        .httpsCallable('checkIn')
        .call<Map<String, dynamic>>({
          'placeId': place.id,
          'latitude': position.latitude,
          'longitude': position.longitude,
          'attemptId': attemptId,
          'tripId': tripId,
          'simulated': simulated,
          'radiusMeters': radiusMeters,
        });
    return CheckIn(
      id: DocIds.checkIn(uid, place.id),
      uid: uid,
      placeId: place.id,
      cityId: response.data['cityId'] as String,
      location: geoFromLatLng(position),
      verified: response.data['verified'] == true,
      simulated: simulated,
      tripId: tripId,
    );
  }
}
