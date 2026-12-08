import 'dart:math';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

import '../../../core/firestore/firestore_paths.dart';

/// Every attempt gets a fresh object so a failed Firestore save can be rolled back
/// without touching the photo currently displayed on other devices.
class ProfilePhotos {
  ProfilePhotos(this.storage);

  final FirebaseStorage storage;

  static String newUploadPath(String uid) {
    final random = Random.secure();
    final revision = List.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
    return StoragePaths.profilePhoto(uid, revision: revision);
  }

  Future<Reference> upload(String uid, Uint8List bytes, String contentType) async {
    final ref = storage.ref(newUploadPath(uid));
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return ref;
  }

  Future<void> remove(Reference ref) async {
    try {
      await ref.delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') rethrow;
    }
  }

  Future<void> removePrevious(String uid, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final bucket = storage.ref().bucket;
    final path = switch (uri.pathSegments) {
      ['v0', 'b', final b, 'o', final path] when b == bucket => path,
      final parts when uri.scheme == 'gs' && uri.host == bucket => parts.join('/'),
      _ => null, // Older profiles may point to an externally hosted avatar.
    };
    if (path == null) return;
    final ref = storage.ref(path);
    if (ref.parent?.fullPath == 'users/$uid' &&
        RegExp(r'^profile(-[a-f0-9]{32})?[.]jpg$').hasMatch(ref.name)) {
      await remove(ref);
    }
  }
}
