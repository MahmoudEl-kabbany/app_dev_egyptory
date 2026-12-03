import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/db.dart';
import '../../../core/firestore/firestore_paths.dart';
import '../../../core/models/models.dart';

/// OWNER: Mahmoud Ashraf. Public plans and join requests (Fig. 7, 8).
///
/// Rules: only the requester can create their request (doc id = their uid),
/// only the trip organizer can accept/reject, and blocked users can't create
/// one. On accept, the organizer adds the requester as a member in the same
/// batch.
class JoinRequestRepository {
  JoinRequestRepository(this._db);

  final Db _db;

  Future<void> sendRequest(String tripId, String requesterUid, {String? message, double? matchScore, String? matchReason}) =>
      _db.joinRequests(tripId).doc(requesterUid).set(JoinRequest(
            requesterId: requesterUid,
            tripId: tripId,
            message: message,
            matchScore: matchScore,
            matchReason: matchReason,
          ));

  Stream<List<JoinRequest>> watchPending(String tripId) => _db
      .joinRequests(tripId)
      .where('status', isEqualTo: JoinRequestStatus.pending.name)
      .orderBy('createdAt')
      .snapshots()
      .map((q) => q.docs.map((d) => d.data()).toList());

  Stream<JoinRequest?> watchMine(String tripId, String uid) =>
      _db.joinRequests(tripId).doc(uid).snapshots().map((s) => s.data());

  Future<void> accept(String tripId, String requesterUid) {
    final batch = _db.raw.batch()
      ..update(_db.joinRequests(tripId).doc(requesterUid), {
        'status': JoinRequestStatus.accepted.name,
        'decidedAt': FieldValue.serverTimestamp(),
      })
      ..set(_db.members(tripId).doc(requesterUid), TripMember(uid: requesterUid, access: MemberAccess.vote))
      ..update(_db.raw.doc('${Col.trips}/$tripId'), {
        'memberIds': FieldValue.arrayUnion([requesterUid]),
      });
    return batch.commit();
  }

  Future<void> reject(String tripId, String requesterUid) => _db.joinRequests(tripId).doc(requesterUid).update({
        'status': JoinRequestStatus.rejected.name,
        'decidedAt': FieldValue.serverTimestamp(),
      });
}
