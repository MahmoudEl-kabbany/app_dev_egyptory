import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/converters.dart';
import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';
import '../../../core/services/location_service.dart';

/// OWNER: Mahmoud Ashraf. Meeting point (Fig. 6).
///
/// While the user shares location for a trip (opt-in per trip), this writes
/// their LocationService position (real OR simulated) to
/// `trips/{tripId}/members/{uid}.location`, throttled. Other members stream
/// the members subcollection to draw live distance + ETA.
///
/// This is also how the demo works: each emulator account's simulated
/// position is written to Firestore (proposal 5D).
class MemberLocationPublisher {
  MemberLocationPublisher(this._db, this._location);

  final Db _db;
  final LocationService _location;
  StreamSubscription<dynamic>? _sub;
  DateTime _last = DateTime.fromMillisecondsSinceEpoch(0);

  String? _uid;

  bool get isPublishing => _sub != null;

  /// Who is being published. The provider stops publishing when the signed-in
  /// user changes, so a sign-out never leaks the next user's position.
  String? get publishingUid => isPublishing ? _uid : null;

  Future<void> start(String tripId, String uid, {Duration every = const Duration(seconds: 5)}) async {
    await stop();
    _uid = uid;
    final ref = _db.members(tripId).doc(uid);
    await ref.update({'sharingLocation': true});
    final first = await _location.current();
    if (first != null) await _write(ref, first);
    _sub = _location.positions.listen((p) {
      if (DateTime.now().difference(_last) < every) return;
      _write(ref, p);
    });
  }

  Future<void> _write(DocumentReference<TripMember> ref, dynamic p) {
    _last = DateTime.now();
    return ref.update({
      'location': geoFromLatLng(p),
      'locationUpdatedAt': FieldValue.serverTimestamp(),
      'simulated': _location.isSimulated,
    });
  }

  Future<void> stop({String? tripId, String? uid}) async {
    await _sub?.cancel();
    _sub = null;
    if (tripId != null && uid != null) {
      await _db.members(tripId).doc(uid).update({'sharingLocation': false, 'location': null});
    }
  }
}
