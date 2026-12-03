import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';

/// OWNER: Mahmoud Magdy.
/// Profiles: `users/{uid}` (private) + `publicProfiles/{uid}` (shared fields).
///
/// IMPORTANT: always write through [saveProfile] so both docs stay in sync
/// and hidden fields never leak to `publicProfiles`.
class ProfileRepository {
  ProfileRepository(this._db);

  final Db _db;

  Stream<AppUser?> watchUser(String uid) => _db.user(uid).snapshots().map((s) => s.data());

  Stream<PublicProfile?> watchPublicProfile(String uid) =>
      _db.publicProfile(uid).snapshots().map((s) => s.data());

  Future<PublicProfile?> getPublicProfile(String uid) async => (await _db.publicProfile(uid).get()).data();

  /// Creates or updates the private profile and its public projection in one
  /// atomic batch. Stats/ratings on the public doc are preserved (merge).
  Future<void> saveProfile(AppUser user) async {
    final batch = _db.raw.batch();
    batch.set(_db.user(user.uid), user, SetOptions(merge: true));
    batch.set(
      _db.raw.doc('${_db.publicProfiles.path}/${user.uid}'),
      PublicProfile.projectionOf(user),
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  Future<void> addFcmToken(String uid, String token) =>
      _db.user(uid).update({'fcmTokens': FieldValue.arrayUnion([token])});
}
