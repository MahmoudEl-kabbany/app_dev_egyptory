import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../../core/firestore/db.dart';
import '../../../core/firestore/firestore_paths.dart';
import '../../../core/models/models.dart';

/// OWNER: Mahmoud Ashraf. Egyptures album (Fig. 12): trip photos with
/// per-photo visibility (only me / my group / everyone).
class PhotoRepository {
  /// [storage] is looked up only when a file is uploaded or deleted, so
  /// browsing the album (and widget tests) never touch Firebase Storage.
  PhotoRepository(this._db, FirebaseStorage Function() storage) : _storageOf = storage;

  final Db _db;
  final FirebaseStorage Function() _storageOf;
  FirebaseStorage get _storage => _storageOf();

  /// Uploads JPEG bytes (downscale first!) and creates the photo doc.
  Future<TripPhoto> upload({
    required Trip trip,
    required String ownerUid,
    required Uint8List jpegBytes,
    PhotoVisibility visibility = PhotoVisibility.group,
    String? placeId,
    String? caption,
  }) async {
    final ref = _db.photos.doc();
    final path = StoragePaths.tripPhoto(trip.id, ref.id);
    final task = await _storage.ref(path).putData(jpegBytes, SettableMetadata(contentType: 'image/jpeg'));
    final url = await task.ref.getDownloadURL();
    final photo = TripPhoto(
      id: ref.id,
      ownerId: ownerUid,
      tripId: trip.id,
      placeId: placeId,
      storagePath: path,
      url: url,
      visibility: visibility,
      tripMemberIds: trip.memberIds,
      caption: caption,
    );
    await ref.set(photo);
    return photo;
  }

  /// Group/everyone photos of a trip, for member [uid]. Firestore queries
  /// must be provably allowed by the rules, so the query includes the same
  /// conditions the rules check (tripMemberIds contains uid). Combine with
  /// [watchMyPhotos] for the "All" tab.
  Stream<List<TripPhoto>> watchTripPhotos(String tripId, String uid) => _db.photos
      .where('tripId', isEqualTo: tripId)
      .where('tripMemberIds', arrayContains: uid)
      .where('hidden', isEqualTo: false)
      .where('visibility', whereIn: [PhotoVisibility.group.name, PhotoVisibility.everyone.name])
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((q) => q.docs.map((d) => d.data()).toList());

  Stream<List<TripPhoto>> watchMyPhotos(String tripId, String uid) => _db.photos
      .where('tripId', isEqualTo: tripId)
      .where('ownerId', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((q) => q.docs.map((d) => d.data()).toList());

  /// Public photos of a place (Everyone visibility) for the place page.
  Stream<List<TripPhoto>> watchPlacePhotos(String placeId) => _db.photos
      .where('placeId', isEqualTo: placeId)
      .where('visibility', isEqualTo: PhotoVisibility.everyone.name)
      .where('hidden', isEqualTo: false)
      .snapshots()
      .map((q) => q.docs.map((d) => d.data()).toList());

  Future<void> setVisibility(String photoId, PhotoVisibility v) =>
      _db.photos.doc(photoId).update({'visibility': v.name, 'updatedAt': FieldValue.serverTimestamp()});

  /// Owner deletes a photo: the file first (ignored if it's already gone),
  /// then the doc, so the album never shows a broken image.
  Future<void> delete(TripPhoto photo) async {
    try {
      await _storage.ref(photo.storagePath).delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') rethrow;
    }
    await _db.photos.doc(photo.id).delete();
  }
}
