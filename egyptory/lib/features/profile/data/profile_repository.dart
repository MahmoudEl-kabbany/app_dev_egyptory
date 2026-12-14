import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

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

  Stream<AppUser?> watchUser(String uid) =>
      _db.user(uid).snapshots().map((s) => s.data());

  Stream<PublicProfile?> watchPublicProfile(String uid) =>
      _db.publicProfile(uid).snapshots().map((s) => s.data());

  Future<PublicProfile?> getPublicProfile(String uid) async =>
      (await _db.publicProfile(uid).get()).data();

  /// Change only this account's premium demo entitlement. Firestore rules
  /// restrict the write to the authenticated user document.
  Future<void> setPremium(String uid, bool value) =>
      _db.user(uid).update({'isPremium': value});

  /// Merge edits against the latest private document before projecting it.
  /// A stale editor must never republish a field another device just hid.
  /// Returns false when another onboarding attempt already created this profile.
  Future<bool> saveProfile(AppUser user, {AppUser? original}) async {
    final private = _db.user(user.uid);
    final public = _db.publicProfile(user.uid);
    return _db.raw.runTransaction<bool>((tx) async {
      final current = (await tx.get(private)).data();
      if (current != null && original == null) return false;
      final publicExists = (await tx.get(public)).exists;
      void publish(AppUser profile) {
        final fields = PublicProfile.projectionOf(profile);
        if (publicExists) {
          tx.update(public, fields);
        } else {
          tx.set(_db.raw.doc(public.path), fields);
        }
      }

      if (current == null) {
        if (original != null) throw StateError('Profile no longer exists');
        tx.set(private, user);
        publish(user);
        return true;
      }
      final baseline = original!;
      final before = baseline.toMap();
      final after = user.toMap();
      if (baseline.photoUrl != user.photoUrl &&
          current.photoUrl != baseline.photoUrl &&
          current.photoUrl != user.photoUrl) {
        throw StateError('The profile photo changed on another device');
      }
      final patch = <String, dynamic>{};
      for (final key in [
        'displayName',
        'photoUrl',
        'gender',
        'birthYear',
        'nationality',
        'languages',
        'homeCityId',
      ]) {
        final previous = before[key];
        final next = after[key];
        final unchanged = previous is List && next is List
            ? listEquals(previous, next)
            : previous == next;
        if (!unchanged) {
          patch[key] = after[key];
        }
      }
      final visibility = current.visibility.toMap();
      final oldVisibility = baseline.visibility.toMap();
      for (final entry in user.visibility.toMap().entries) {
        if (oldVisibility[entry.key] != entry.value) {
          visibility[entry.key] = entry.value;
        }
      }
      patch['visibility'] = visibility;
      final merged = AppUser.fromMap(user.uid, {...current.toMap(), ...patch});
      if (current.photoUrl != null && current.photoUrl != merged.photoUrl) {
        patch['pendingPhotoRemovals'] = FieldValue.arrayUnion([
          current.photoUrl,
        ]);
      }
      tx.update(private, patch);
      publish(merged);
      return true;
    });
  }

  /// Keep old photos queued privately until Storage confirms deletion. A later
  /// edit can finish cleanup if the app closes after the profile commit.
  Future<void> removePendingPhotos(
    String uid,
    Future<void> Function(String url) remove,
  ) async {
    final private = _db.raw.doc(_db.user(uid).path);
    final data = (await private.get()).data();
    final pending = data?['pendingPhotoRemovals'] as List<dynamic>?;
    for (final url in pending?.whereType<String>() ?? const <String>[]) {
      if (url != data?['photoUrl']) await remove(url);
      await private.update({
        'pendingPhotoRemovals': FieldValue.arrayRemove([url]),
      });
    }
  }

  Future<void> addFcmToken(String uid, String token) => _db.user(uid).update({
    'fcmTokens': FieldValue.arrayUnion([token]),
  });

  Future<void> removeFcmToken(String uid, String token) => _db.user(uid).update({
    'fcmTokens': FieldValue.arrayRemove([token]),
  });
}
