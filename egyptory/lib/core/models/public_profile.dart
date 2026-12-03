import 'package:cloud_firestore/cloud_firestore.dart';

import '../firestore/converters.dart';
import 'app_user.dart';
import 'enums.dart';

class RatingSummary {
  final double avg;
  final int count;
  const RatingSummary({this.avg = 0, this.count = 0});

  factory RatingSummary.fromMap(Map<String, dynamic> m) =>
      RatingSummary(avg: toDouble(m['avg']), count: toInt(m['count']));
  Map<String, dynamic> toMap() => {'avg': avg, 'count': count};
}

/// `publicProfiles/{uid}`: what OTHER users can see. It only ever contains
/// the fields the owner chose to show (null = hidden). It's written in the same
/// batch as `users/{uid}` by the profile repository; use [PublicProfile.fromUser].
///
/// Firestore rules are per-document, not per-field, which is why this is a
/// separate document instead of a field mask on `users`.
class PublicProfile {
  final String uid;
  final String displayName;
  final String? photoUrl;
  final UserRole role;
  final Gender? gender;
  final int? age;
  final String? nationality;
  final List<String>? languages;
  final String? homeCityId;
  final RatingSummary tripMateRating;
  final int plansJoined;
  final int citiesExplored;
  final List<String> unlockedCityIds; // passport stamps / gold cities

  const PublicProfile({
    required this.uid,
    required this.displayName,
    this.photoUrl,
    this.role = UserRole.traveler,
    this.gender,
    this.age,
    this.nationality,
    this.languages,
    this.homeCityId,
    this.tripMateRating = const RatingSummary(),
    this.plansJoined = 0,
    this.citiesExplored = 0,
    this.unlockedCityIds = const [],
  });

  /// Builds the public projection of a private profile, honouring visibility.
  /// Stats/rating are NOT set here: they are maintained by reviews/check-ins
  /// and must be preserved with `SetOptions(merge: true)`.
  static Map<String, dynamic> projectionOf(AppUser u) => {
        'displayName': u.displayName,
        'photoUrl': u.photoUrl,
        'role': u.role.name,
        'gender': u.visibility.gender ? u.gender.name : null,
        'age': u.visibility.age ? u.age : null,
        'nationality': u.visibility.nationality ? u.nationality : null,
        'languages': u.visibility.languages ? u.languages : null,
        'homeCityId': u.visibility.homeCity ? u.homeCityId : null,
      };

  factory PublicProfile.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      PublicProfile.fromMap(doc.id, doc.data() ?? const {});

  factory PublicProfile.fromMap(String uid, Map<String, dynamic> m) => PublicProfile(
        uid: uid,
        displayName: m['displayName'] as String? ?? '',
        photoUrl: m['photoUrl'] as String?,
        role: enumFrom(UserRole.values, m['role'], UserRole.traveler),
        gender: m['gender'] == null ? null : enumFrom(Gender.values, m['gender'], Gender.unspecified),
        age: m['age'] as int?,
        nationality: m['nationality'] as String?,
        languages: m['languages'] == null ? null : stringList(m['languages']),
        homeCityId: m['homeCityId'] as String?,
        tripMateRating: RatingSummary.fromMap(mapFrom(m['tripMateRating'])),
        plansJoined: toInt(m['plansJoined']),
        citiesExplored: toInt(m['citiesExplored']),
        unlockedCityIds: stringList(m['unlockedCityIds']),
      );

  Map<String, dynamic> toMap() => {
        'displayName': displayName,
        'photoUrl': photoUrl,
        'role': role.name,
        'gender': gender?.name,
        'age': age,
        'nationality': nationality,
        'languages': languages,
        'homeCityId': homeCityId,
        'tripMateRating': tripMateRating.toMap(),
        'plansJoined': plansJoined,
        'citiesExplored': citiesExplored,
        'unlockedCityIds': unlockedCityIds,
      };

  /// "Local" badge: shown when the user's (public) home city matches.
  bool isLocalOf(String cityId) => homeCityId == cityId;
}
