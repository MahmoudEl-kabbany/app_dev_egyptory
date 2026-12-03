import 'package:cloud_firestore/cloud_firestore.dart';

import '../firestore/converters.dart';
import 'enums.dart';

/// `reviews/{id}`: a review of a place, restaurant, city or trip mate.
/// Rules allow creating one only after a check-in or a completed trip.
class Review {
  final String id;
  final ReviewTargetType targetType;
  final String targetId;
  final String? cityId;
  final String authorId;
  final String authorName; // denormalized
  final String? authorNationality; // for "filter by nationality"
  final String authorLanguage;
  final int rating; // 1-5
  final String text;
  final String? tripId;
  final bool hidden;
  final DateTime? createdAt;

  const Review({
    required this.id,
    required this.targetType,
    required this.targetId,
    required this.authorId,
    required this.authorName,
    required this.rating,
    required this.text,
    this.cityId,
    this.authorNationality,
    this.authorLanguage = 'en',
    this.tripId,
    this.hidden = false,
    this.createdAt,
  });

  factory Review.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Review.fromMap(doc.id, doc.data() ?? const {});

  factory Review.fromMap(String id, Map<String, dynamic> m) => Review(
        id: id,
        targetType: enumFrom(ReviewTargetType.values, m['targetType'], ReviewTargetType.place),
        targetId: m['targetId'] as String? ?? '',
        cityId: m['cityId'] as String?,
        authorId: m['authorId'] as String? ?? '',
        authorName: m['authorName'] as String? ?? '',
        authorNationality: m['authorNationality'] as String?,
        authorLanguage: m['authorLanguage'] as String? ?? 'en',
        rating: toInt(m['rating'], 5),
        text: m['text'] as String? ?? '',
        tripId: m['tripId'] as String?,
        hidden: m['hidden'] == true,
        createdAt: dateFrom(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'targetType': targetType.name,
        'targetId': targetId,
        'cityId': cityId,
        'authorId': authorId,
        'authorName': authorName,
        'authorNationality': authorNationality,
        'authorLanguage': authorLanguage,
        'rating': rating,
        'text': text,
        'tripId': tripId,
        'hidden': hidden,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : tsFrom(createdAt),
      };
}

/// `tips/{id}`: local tips about niche places, with a "Local" badge.
class Tip {
  final String id;
  final String placeId;
  final String cityId;
  final String authorId;
  final String authorName;
  final String text;
  final bool isLocal; // author's homeCityId == cityId at time of posting
  final bool hidden;
  final DateTime? createdAt;

  const Tip({
    required this.id,
    required this.placeId,
    required this.cityId,
    required this.authorId,
    required this.authorName,
    required this.text,
    this.isLocal = false,
    this.hidden = false,
    this.createdAt,
  });

  factory Tip.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Tip.fromMap(doc.id, doc.data() ?? const {});

  factory Tip.fromMap(String id, Map<String, dynamic> m) => Tip(
        id: id,
        placeId: m['placeId'] as String? ?? '',
        cityId: m['cityId'] as String? ?? '',
        authorId: m['authorId'] as String? ?? '',
        authorName: m['authorName'] as String? ?? '',
        text: m['text'] as String? ?? '',
        isLocal: m['isLocal'] == true,
        hidden: m['hidden'] == true,
        createdAt: dateFrom(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'placeId': placeId,
        'cityId': cityId,
        'authorId': authorId,
        'authorName': authorName,
        'text': text,
        'isLocal': isLocal,
        'hidden': hidden,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : tsFrom(createdAt),
      };
}

/// `checkIns/{id}`: a GPS-verified visit. Turns the place/city gold and
/// unlocks reviews.
class CheckIn {
  final String id;
  final String uid;
  final String placeId;
  final String cityId;
  final String? tripId;
  final GeoPoint location;
  final bool verified; // within radius of the place
  final bool simulated; // came from demo LocationService
  final DateTime? createdAt;

  const CheckIn({
    required this.id,
    required this.uid,
    required this.placeId,
    required this.cityId,
    required this.location,
    this.tripId,
    this.verified = false,
    this.simulated = false,
    this.createdAt,
  });

  factory CheckIn.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      CheckIn.fromMap(doc.id, doc.data() ?? const {});

  factory CheckIn.fromMap(String id, Map<String, dynamic> m) => CheckIn(
        id: id,
        uid: m['uid'] as String? ?? '',
        placeId: m['placeId'] as String? ?? '',
        cityId: m['cityId'] as String? ?? '',
        tripId: m['tripId'] as String?,
        location: geoFrom(m['location']) ?? const GeoPoint(0, 0),
        verified: m['verified'] == true,
        simulated: m['simulated'] == true,
        createdAt: dateFrom(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'placeId': placeId,
        'cityId': cityId,
        'tripId': tripId,
        'location': location,
        'verified': verified,
        'simulated': simulated,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : tsFrom(createdAt),
      };
}

/// `photos/{id}`: Egyptures album photo with per-photo visibility.
class TripPhoto {
  final String id;
  final String ownerId;
  final String tripId;
  final String? placeId;
  final String storagePath;
  final String? url;
  final PhotoVisibility visibility;
  final List<String> tripMemberIds; // denormalized so rules can check "group"
  final String? caption;
  final int reportCount;
  final bool hidden; // set by Cloud Function after reportHideThreshold reports
  final DateTime? createdAt;

  const TripPhoto({
    required this.id,
    required this.ownerId,
    required this.tripId,
    required this.storagePath,
    this.placeId,
    this.url,
    this.visibility = PhotoVisibility.group,
    this.tripMemberIds = const [],
    this.caption,
    this.reportCount = 0,
    this.hidden = false,
    this.createdAt,
  });

  factory TripPhoto.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      TripPhoto.fromMap(doc.id, doc.data() ?? const {});

  factory TripPhoto.fromMap(String id, Map<String, dynamic> m) => TripPhoto(
        id: id,
        ownerId: m['ownerId'] as String? ?? '',
        tripId: m['tripId'] as String? ?? '',
        placeId: m['placeId'] as String?,
        storagePath: m['storagePath'] as String? ?? '',
        url: m['url'] as String?,
        visibility: enumFrom(PhotoVisibility.values, m['visibility'], PhotoVisibility.group),
        tripMemberIds: stringList(m['tripMemberIds']),
        caption: m['caption'] as String?,
        reportCount: toInt(m['reportCount']),
        hidden: m['hidden'] == true,
        createdAt: dateFrom(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'ownerId': ownerId,
        'tripId': tripId,
        'placeId': placeId,
        'storagePath': storagePath,
        'url': url,
        'visibility': visibility.name,
        'tripMemberIds': tripMemberIds,
        'caption': caption,
        'reportCount': reportCount,
        'hidden': hidden,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : tsFrom(createdAt),
      };
}

/// `reports/{id}`: write-only for clients; processed by Cloud Functions.
class Report {
  final String id;
  final String reporterId;
  final ReportTargetType targetType;
  final String targetId;
  final String reason;
  final DateTime? createdAt;

  const Report({
    required this.id,
    required this.reporterId,
    required this.targetType,
    required this.targetId,
    required this.reason,
    this.createdAt,
  });

  factory Report.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? const {};
    return Report(
      id: doc.id,
      reporterId: m['reporterId'] as String? ?? '',
      targetType: enumFrom(ReportTargetType.values, m['targetType'], ReportTargetType.user),
      targetId: m['targetId'] as String? ?? '',
      reason: m['reason'] as String? ?? '',
      createdAt: dateFrom(m['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'reporterId': reporterId,
        'targetType': targetType.name,
        'targetId': targetId,
        'reason': reason,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

/// `blocks/{blockerUid_blockedUid}`: use DocIds.block().
class Block {
  final String blockerId;
  final String blockedId;
  final DateTime? createdAt;

  const Block({required this.blockerId, required this.blockedId, this.createdAt});

  factory Block.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? const {};
    return Block(
      blockerId: m['blockerId'] as String? ?? '',
      blockedId: m['blockedId'] as String? ?? '',
      createdAt: dateFrom(m['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'blockerId': blockerId,
        'blockedId': blockedId,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
