import 'package:cloud_firestore/cloud_firestore.dart';

import '../firestore/converters.dart';
import 'enums.dart';

/// Limits a public plan's creator puts on who may request to join.
class JoinLimits {
  final Gender? gender; // e.g. female = "women only"
  final int? minAge;
  final int? maxAge;
  final int? maxMembers;

  const JoinLimits({this.gender, this.minAge, this.maxAge, this.maxMembers});

  bool get isEmpty =>
      gender == null && minAge == null && maxAge == null && maxMembers == null;

  factory JoinLimits.fromMap(Map<String, dynamic> m) => JoinLimits(
    gender: m['gender'] == null
        ? null
        : enumFrom(Gender.values, m['gender'], Gender.unspecified),
    minAge: m['minAge'] as int?,
    maxAge: m['maxAge'] as int?,
    maxMembers: m['maxMembers'] as int?,
  );

  Map<String, dynamic> toMap() => {
    'gender': gender?.name,
    'minAge': minAge,
    'maxAge': maxAge,
    'maxMembers': maxMembers,
  };
}

class MeetingPoint {
  final GeoPoint location;
  final String label;
  final String setBy;
  final String? placeId;

  const MeetingPoint({
    required this.location,
    required this.label,
    required this.setBy,
    this.placeId,
  });

  factory MeetingPoint.fromMap(Map<String, dynamic> m) => MeetingPoint(
    location: geoFrom(m['location']) ?? const GeoPoint(0, 0),
    label: m['label'] as String? ?? '',
    setBy: m['setBy'] as String? ?? '',
    placeId: m['placeId'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'location': location,
    'label': label,
    'setBy': setBy,
    'placeId': placeId,
  };
}

/// `trips/{tripId}`: one city, one or more days.
/// Subcollections: members, days, stops, votes, joinRequests.
class Trip {
  final String id;
  final String cityId;
  final String title;
  final DateTime startDate;
  final int dayCount;
  final String organizerId;

  /// Every member's uid, kept in sync with the members subcollection.
  /// Used by security rules (`request.auth.uid in resource.data.memberIds`)
  /// and by `where('memberIds', arrayContains: uid)` for "my trips".
  final List<String> memberIds;
  final TripStatus status;
  final TripVisibility visibility;
  final JoinLimits joinLimits;
  final String? inviteCode; // default code (vote access)

  /// Extra invite codes by access level, e.g. {'edit': 'K7P2QX'}. Created by
  /// the organizer on demand (TripRepository.inviteCodeFor).
  final Map<String, String> accessCodes;
  final List<String> mergedTastes;
  final List<String> tasteConflicts;
  final Pace pace;
  final bool noFeatured; // premium: "no featured places"
  final bool isFamilyTrip;
  final List<String> languages; // for matching (shared language rule)
  final MeetingPoint? meetingPoint;
  final DateTime? createdAt;

  const Trip({
    required this.id,
    required this.cityId,
    required this.title,
    required this.startDate,
    required this.organizerId,
    this.dayCount = 1,
    this.memberIds = const [],
    this.status = TripStatus.planning,
    this.visibility = TripVisibility.private,
    this.joinLimits = const JoinLimits(),
    this.inviteCode,
    this.accessCodes = const {},
    this.mergedTastes = const [],
    this.tasteConflicts = const [],
    this.pace = Pace.medium,
    this.noFeatured = false,
    this.isFamilyTrip = false,
    this.languages = const [],
    this.meetingPoint,
    this.createdAt,
  });

  DateTime get endDate => startDate.add(Duration(days: dayCount - 1));
  bool get isLocked => status != TripStatus.planning;
  bool get isPublic => visibility == TripVisibility.public;
  bool isOrganizer(String uid) => organizerId == uid;

  factory Trip.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Trip.fromMap(doc.id, doc.data() ?? const {});

  factory Trip.fromMap(String id, Map<String, dynamic> m) => Trip(
    id: id,
    cityId: m['cityId'] as String? ?? '',
    title: m['title'] as String? ?? '',
    startDate: dateFrom(m['startDate']) ?? DateTime.now(),
    dayCount: toInt(m['dayCount'], 1),
    organizerId: m['organizerId'] as String? ?? '',
    memberIds: stringList(m['memberIds']),
    status: enumFrom(TripStatus.values, m['status'], TripStatus.planning),
    visibility: enumFrom(
      TripVisibility.values,
      m['visibility'],
      TripVisibility.private,
    ),
    joinLimits: JoinLimits.fromMap(mapFrom(m['joinLimits'])),
    inviteCode: m['inviteCode'] as String?,
    accessCodes: mapFrom(m['accessCodes']).map((k, v) => MapEntry(k, '$v')),
    mergedTastes: stringList(m['mergedTastes']),
    tasteConflicts: stringList(m['tasteConflicts']),
    pace: enumFrom(Pace.values, m['pace'], Pace.medium),
    noFeatured: m['noFeatured'] == true,
    isFamilyTrip: m['isFamilyTrip'] == true,
    languages: stringList(m['languages']),
    meetingPoint: m['meetingPoint'] == null
        ? null
        : MeetingPoint.fromMap(mapFrom(m['meetingPoint'])),
    createdAt: dateFrom(m['createdAt']),
  );

  Map<String, dynamic> toMap() => {
    'cityId': cityId,
    'title': title,
    'startDate': tsFrom(startDate),
    'endDate': tsFrom(endDate), // stored for range queries (matching)
    'dayCount': dayCount,
    'organizerId': organizerId,
    'memberIds': memberIds,
    'status': status.name,
    'visibility': visibility.name,
    'joinLimits': joinLimits.toMap(),
    'inviteCode': inviteCode,
    'accessCodes': accessCodes,
    'mergedTastes': mergedTastes,
    'tasteConflicts': tasteConflicts,
    'pace': pace.name,
    'noFeatured': noFeatured,
    'isFamilyTrip': isFamilyTrip,
    'languages': languages,
    'meetingPoint': meetingPoint?.toMap(),
    'createdAt': createdAt == null
        ? FieldValue.serverTimestamp()
        : tsFrom(createdAt),
  };

  Trip copyWith({
    String? title,
    DateTime? startDate,
    int? dayCount,
    List<String>? memberIds,
    TripStatus? status,
    TripVisibility? visibility,
    JoinLimits? joinLimits,
    String? inviteCode,
    List<String>? mergedTastes,
    List<String>? tasteConflicts,
    Pace? pace,
    bool? noFeatured,
    bool? isFamilyTrip,
    List<String>? languages,
    MeetingPoint? meetingPoint,
  }) => Trip(
    id: id,
    cityId: cityId,
    organizerId: organizerId,
    createdAt: createdAt,
    title: title ?? this.title,
    startDate: startDate ?? this.startDate,
    dayCount: dayCount ?? this.dayCount,
    memberIds: memberIds ?? this.memberIds,
    status: status ?? this.status,
    visibility: visibility ?? this.visibility,
    joinLimits: joinLimits ?? this.joinLimits,
    inviteCode: inviteCode ?? this.inviteCode,
    accessCodes: accessCodes,
    mergedTastes: mergedTastes ?? this.mergedTastes,
    tasteConflicts: tasteConflicts ?? this.tasteConflicts,
    pace: pace ?? this.pace,
    noFeatured: noFeatured ?? this.noFeatured,
    isFamilyTrip: isFamilyTrip ?? this.isFamilyTrip,
    languages: languages ?? this.languages,
    meetingPoint: meetingPoint ?? this.meetingPoint,
  );
}
