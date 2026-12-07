import 'package:cloud_firestore/cloud_firestore.dart';

import '../firestore/converters.dart';
import 'enums.dart';

/// `trips/{tripId}/members/{uid}`
class TripMember {
  final String uid;
  final MemberAccess access;
  final List<String> tastes;
  final DateTime? joinedAt;

  /// Location sharing is opt-in per trip (proposal section 5C).
  final bool sharingLocation;
  final GeoPoint? location;
  final DateTime? locationUpdatedAt;
  final bool simulated; // position comes from the demo LocationService

  const TripMember({
    required this.uid,
    this.access = MemberAccess.vote,
    this.tastes = const [],
    this.joinedAt,
    this.sharingLocation = false,
    this.location,
    this.locationUpdatedAt,
    this.simulated = false,
  });

  factory TripMember.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      TripMember.fromMap(doc.id, doc.data() ?? const {});

  factory TripMember.fromMap(String uid, Map<String, dynamic> m) => TripMember(
        uid: uid,
        access: enumFrom(MemberAccess.values, m['access'], MemberAccess.vote),
        tastes: stringList(m['tastes']),
        joinedAt: dateFrom(m['joinedAt']),
        sharingLocation: m['sharingLocation'] == true,
        location: geoFrom(m['location']),
        locationUpdatedAt: dateFrom(m['locationUpdatedAt']),
        simulated: m['simulated'] == true,
      );

  Map<String, dynamic> toMap() => {
        'access': access.name,
        'tastes': tastes,
        'joinedAt': joinedAt == null ? FieldValue.serverTimestamp() : tsFrom(joinedAt),
        'sharingLocation': sharingLocation,
        'location': location,
        'locationUpdatedAt': tsFrom(locationUpdatedAt),
        'simulated': simulated,
      };
}

/// `trips/{tripId}/days/{dayIndex}`: dayIndex is "0", "1", ...
class TripDay {
  final int index;
  final DateTime date;
  final String? title;

  const TripDay({required this.index, required this.date, this.title});

  factory TripDay.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      TripDay.fromMap(doc.id, doc.data() ?? const {});

  factory TripDay.fromMap(String id, Map<String, dynamic> m) => TripDay(
        index: int.tryParse(id) ?? toInt(m['index']),
        date: dateFrom(m['date']) ?? DateTime.now(),
        title: m['title'] as String?,
      );

  Map<String, dynamic> toMap() => {'index': index, 'date': tsFrom(date), 'title': title};
}

/// `trips/{tripId}/stops/{stopId}`: one stop of the live plan.
/// Ordering (order, startTime, walkMinFromPrev) is computed by CODE (route
/// optimizer + OSRM), never by the model.
class Stop {
  final String id;
  final int dayIndex;
  final int order;
  final String placeId;
  final String placeName; // denormalized for fast lists
  final String? startTime; // "09:00"
  final int durationMin;
  final int? walkMinFromPrev;
  final String proposedBy; // uid or "ai"
  final bool isFeatured; // always labelled "Featured" in UI
  final int boostCount; // maintained by Cloud Function from votes
  final int vetoCount;
  final String? note; // e.g. "Taxi recommended · Hot hours, bring water"

  /// One-sentence AI reason for the stop (planner), e.g. "Explore ancient
  /// history through the remarkable tombs." Kept apart from [note] so a
  /// practical note is never shown as a reason.
  final String? reason;

  const Stop({
    required this.id,
    required this.dayIndex,
    required this.order,
    required this.placeId,
    required this.placeName,
    this.startTime,
    this.durationMin = 60,
    this.walkMinFromPrev,
    this.proposedBy = 'ai',
    this.isFeatured = false,
    this.boostCount = 0,
    this.vetoCount = 0,
    this.note,
    this.reason,
  });

  factory Stop.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Stop.fromMap(doc.id, doc.data() ?? const {});

  factory Stop.fromMap(String id, Map<String, dynamic> m) => Stop(
        id: id,
        dayIndex: toInt(m['dayIndex']),
        order: toInt(m['order']),
        placeId: m['placeId'] as String? ?? '',
        placeName: m['placeName'] as String? ?? '',
        startTime: m['startTime'] as String?,
        durationMin: toInt(m['durationMin'], 60),
        walkMinFromPrev: m['walkMinFromPrev'] as int?,
        proposedBy: m['proposedBy'] as String? ?? 'ai',
        isFeatured: m['isFeatured'] == true,
        boostCount: toInt(m['boostCount']),
        vetoCount: toInt(m['vetoCount']),
        note: m['note'] as String?,
        reason: m['reason'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'dayIndex': dayIndex,
        'order': order,
        'placeId': placeId,
        'placeName': placeName,
        'startTime': startTime,
        'durationMin': durationMin,
        'walkMinFromPrev': walkMinFromPrev,
        'proposedBy': proposedBy,
        'isFeatured': isFeatured,
        'boostCount': boostCount,
        'vetoCount': vetoCount,
        'note': note,
        'reason': reason,
      };

  Stop copyWith({
    int? dayIndex,
    int? order,
    String? startTime,
    int? durationMin,
    int? walkMinFromPrev,
    String? note,
    String? reason,
  }) =>
      Stop(
        id: id,
        placeId: placeId,
        placeName: placeName,
        proposedBy: proposedBy,
        isFeatured: isFeatured,
        boostCount: boostCount,
        vetoCount: vetoCount,
        dayIndex: dayIndex ?? this.dayIndex,
        order: order ?? this.order,
        startTime: startTime ?? this.startTime,
        durationMin: durationMin ?? this.durationMin,
        walkMinFromPrev: walkMinFromPrev ?? this.walkMinFromPrev,
        note: note ?? this.note,
        reason: reason ?? this.reason,
      );
}

/// `trips/{tripId}/votes/{stopId_uid}`: use DocIds.vote(). One per user per stop.
class Vote {
  final String stopId;
  final String uid;
  final VoteType type;
  final DateTime? createdAt;

  const Vote({required this.stopId, required this.uid, required this.type, this.createdAt});

  factory Vote.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) => Vote.fromMap(doc.data() ?? const {});

  factory Vote.fromMap(Map<String, dynamic> m) => Vote(
        stopId: m['stopId'] as String? ?? '',
        uid: m['uid'] as String? ?? '',
        type: enumFrom(VoteType.values, m['type'], VoteType.boost),
        createdAt: dateFrom(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'stopId': stopId,
        'uid': uid,
        'type': type.name,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

/// `trips/{tripId}/joinRequests/{requesterUid}`: doc ID = requester uid,
/// so a user can only have one request per trip.
class JoinRequest {
  final String requesterId;
  final String tripId;
  final JoinRequestStatus status;
  final String? message;
  final double? matchScore; // 0-1 from MatchingService
  final String? matchReason; // one-line AI reason
  final List<String> tastes; // requester's tastes, copied to their member doc on accept
  final DateTime? createdAt;
  final DateTime? decidedAt;

  const JoinRequest({
    required this.requesterId,
    required this.tripId,
    this.status = JoinRequestStatus.pending,
    this.message,
    this.matchScore,
    this.matchReason,
    this.tastes = const [],
    this.createdAt,
    this.decidedAt,
  });

  factory JoinRequest.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) => JoinRequest.fromMap(
        doc.id,
        doc.reference.parent.parent?.id ?? '',
        doc.data() ?? const {},
      );

  factory JoinRequest.fromMap(String requesterId, String tripId, Map<String, dynamic> m) => JoinRequest(
        requesterId: requesterId,
        tripId: tripId,
        status: enumFrom(JoinRequestStatus.values, m['status'], JoinRequestStatus.pending),
        message: m['message'] as String?,
        matchScore: (m['matchScore'] as num?)?.toDouble(),
        matchReason: m['matchReason'] as String?,
        tastes: stringList(m['tastes']),
        createdAt: dateFrom(m['createdAt']),
        decidedAt: dateFrom(m['decidedAt']),
      );

  Map<String, dynamic> toMap() => {
        'requesterId': requesterId,
        'status': status.name,
        'message': message,
        'matchScore': matchScore,
        'matchReason': matchReason,
        'tastes': tastes,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : tsFrom(createdAt),
        'decidedAt': tsFrom(decidedAt),
      };
}

/// `inviteCodes/{code}`: lets someone join by a short code without being
/// able to list all trips. Code is 6 uppercase chars, e.g. "LXR7QK".
class InviteCode {
  final String code;
  final String tripId;
  final MemberAccess access;
  final String createdBy;
  final DateTime? expiresAt;

  const InviteCode({
    required this.code,
    required this.tripId,
    required this.createdBy,
    this.access = MemberAccess.vote,
    this.expiresAt,
  });

  factory InviteCode.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? const {};
    return InviteCode(
      code: doc.id,
      tripId: m['tripId'] as String? ?? '',
      createdBy: m['createdBy'] as String? ?? '',
      access: enumFrom(MemberAccess.values, m['access'], MemberAccess.vote),
      expiresAt: dateFrom(m['expiresAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'tripId': tripId,
        'createdBy': createdBy,
        'access': access.name,
        'expiresAt': tsFrom(expiresAt),
      };
}
