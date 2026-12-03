import 'package:cloud_firestore/cloud_firestore.dart';

import '../firestore/converters.dart';
import 'enums.dart';

/// Which profile details a user chooses to show to others.
class ProfileVisibility {
  final bool gender;
  final bool age;
  final bool nationality;
  final bool languages;
  final bool homeCity;

  const ProfileVisibility({
    this.gender = false,
    this.age = false,
    this.nationality = true,
    this.languages = true,
    this.homeCity = true,
  });

  factory ProfileVisibility.fromMap(Map<String, dynamic> m) => ProfileVisibility(
        gender: m['gender'] == true,
        age: m['age'] == true,
        nationality: m['nationality'] != false,
        languages: m['languages'] != false,
        homeCity: m['homeCity'] != false,
      );

  Map<String, dynamic> toMap() => {
        'gender': gender,
        'age': age,
        'nationality': nationality,
        'languages': languages,
        'homeCity': homeCity,
      };

  ProfileVisibility copyWith({bool? gender, bool? age, bool? nationality, bool? languages, bool? homeCity}) =>
      ProfileVisibility(
        gender: gender ?? this.gender,
        age: age ?? this.age,
        nationality: nationality ?? this.nationality,
        languages: languages ?? this.languages,
        homeCity: homeCity ?? this.homeCity,
      );
}

/// `users/{uid}`: the PRIVATE full profile. Readable/writable by its owner
/// only. Other users read [PublicProfile] instead.
class AppUser {
  final String uid;
  final String displayName;
  final String? email;
  final String? photoUrl;
  final UserRole role;
  final Gender gender;
  final int? birthYear;
  final String? nationality; // ISO 3166-1 alpha-2, e.g. "EG", "FR"
  final List<String> languages; // ISO 639-1, e.g. ["ar", "en"]
  final String? homeCityId; // -> cities/{cityId}; drives the "Local" badge
  final ProfileVisibility visibility;
  final bool isPremium;
  final List<String> fcmTokens;
  final String locale; // "en" | "ar"
  final DateTime? createdAt;

  const AppUser({
    required this.uid,
    required this.displayName,
    this.email,
    this.photoUrl,
    this.role = UserRole.traveler,
    this.gender = Gender.unspecified,
    this.birthYear,
    this.nationality,
    this.languages = const [],
    this.homeCityId,
    this.visibility = const ProfileVisibility(),
    this.isPremium = false,
    this.fcmTokens = const [],
    this.locale = 'en',
    this.createdAt,
  });

  int? get age => birthYear == null ? null : DateTime.now().year - birthYear!;
  bool get isRestaurantOwner => role == UserRole.restaurantOwner;

  factory AppUser.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      AppUser.fromMap(doc.id, doc.data() ?? const {});

  factory AppUser.fromMap(String uid, Map<String, dynamic> m) => AppUser(
        uid: uid,
        displayName: m['displayName'] as String? ?? '',
        email: m['email'] as String?,
        photoUrl: m['photoUrl'] as String?,
        role: enumFrom(UserRole.values, m['role'], UserRole.traveler),
        gender: enumFrom(Gender.values, m['gender'], Gender.unspecified),
        birthYear: m['birthYear'] as int?,
        nationality: m['nationality'] as String?,
        languages: stringList(m['languages']),
        homeCityId: m['homeCityId'] as String?,
        visibility: ProfileVisibility.fromMap(mapFrom(m['visibility'])),
        isPremium: m['isPremium'] == true,
        fcmTokens: stringList(m['fcmTokens']),
        locale: m['locale'] as String? ?? 'en',
        createdAt: dateFrom(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'displayName': displayName,
        'email': email,
        'photoUrl': photoUrl,
        'role': role.name,
        'gender': gender.name,
        'birthYear': birthYear,
        'nationality': nationality,
        'languages': languages,
        'homeCityId': homeCityId,
        'visibility': visibility.toMap(),
        'isPremium': isPremium,
        'fcmTokens': fcmTokens,
        'locale': locale,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : tsFrom(createdAt),
      };

  AppUser copyWith({
    String? displayName,
    String? photoUrl,
    UserRole? role,
    Gender? gender,
    int? birthYear,
    String? nationality,
    List<String>? languages,
    String? homeCityId,
    ProfileVisibility? visibility,
    bool? isPremium,
    String? locale,
  }) =>
      AppUser(
        uid: uid,
        displayName: displayName ?? this.displayName,
        email: email,
        photoUrl: photoUrl ?? this.photoUrl,
        role: role ?? this.role,
        gender: gender ?? this.gender,
        birthYear: birthYear ?? this.birthYear,
        nationality: nationality ?? this.nationality,
        languages: languages ?? this.languages,
        homeCityId: homeCityId ?? this.homeCityId,
        visibility: visibility ?? this.visibility,
        isPremium: isPremium ?? this.isPremium,
        fcmTokens: fcmTokens,
        locale: locale ?? this.locale,
        createdAt: createdAt,
      );
}
