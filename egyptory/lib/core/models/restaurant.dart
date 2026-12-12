import 'package:cloud_firestore/cloud_firestore.dart';

import '../firestore/converters.dart';
import 'enums.dart';
import 'place.dart';

/// `restaurants/{id}`: owned by a restaurantOwner user. Linked to a
/// `places/{placeId}` doc (type restaurant) so it can appear in plans.
class Restaurant {
  final String id;
  final String ownerId;
  final String placeId;
  final String cityId;
  final String name;
  final String nameEn;
  final String nameAr;
  final String? cuisine;
  final String? phone;
  final GeoPoint? location;
  final OpeningHours openingHours;
  final int avgVisitMin;
  final List<String> tags;
  final bool outdoor;
  final bool familyFriendly;
  final String? descriptionEn;
  final String? descriptionAr;
  final DateTime? featuredUntil; // null / past = not featured
  final List<MealSlot> featuredSlots;
  final bool featuredForFamilyTrips;
  final int plansThisWeek; // "how often it appears in plans"
  final String? plansThisWeekWeek;
  final int pageTaps;
  final double ratingAvg;
  final String? pendingFeaturingRequestId;
  final String? activeFeaturingRequestId;

  const Restaurant({
    required this.id,
    required this.ownerId,
    required this.placeId,
    required this.cityId,
    required this.name,
    String? nameEn,
    this.nameAr = '',
    this.cuisine,
    this.phone,
    this.location,
    this.openingHours = const OpeningHours({}),
    this.avgVisitMin = 75,
    this.tags = const [],
    this.outdoor = false,
    this.familyFriendly = false,
    this.descriptionEn,
    this.descriptionAr,
    this.featuredUntil,
    this.featuredSlots = const [],
    this.featuredForFamilyTrips = false,
    this.plansThisWeek = 0,
    this.plansThisWeekWeek,
    this.pageTaps = 0,
    this.ratingAvg = 0,
    this.pendingFeaturingRequestId,
    this.activeFeaturingRequestId,
  }) : nameEn = nameEn ?? name;

  bool get isFeaturedNow =>
      featuredUntil != null && featuredUntil!.isAfter(DateTime.now());

  factory Restaurant.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) => Restaurant.fromMap(doc.id, doc.data() ?? const {});

  factory Restaurant.fromMap(String id, Map<String, dynamic> m) => Restaurant(
    id: id,
    ownerId: m['ownerId'] as String? ?? '',
    placeId: m['placeId'] as String? ?? '',
    cityId: m['cityId'] as String? ?? '',
    name: m['name'] as String? ?? '',
    nameEn: m['nameEn'] as String? ?? m['name'] as String? ?? '',
    nameAr: m['nameAr'] as String? ?? '',
    cuisine: m['cuisine'] as String?,
    phone: m['phone'] as String?,
    location: geoFrom(m['location']),
    openingHours: OpeningHours.fromMap(mapFrom(m['openingHours'])),
    avgVisitMin: toInt(m['avgVisitMin'], 75),
    tags: stringList(m['tags']),
    outdoor: m['outdoor'] == true,
    familyFriendly: m['familyFriendly'] == true,
    descriptionEn: m['descriptionEn'] as String?,
    descriptionAr: m['descriptionAr'] as String?,
    featuredUntil: dateFrom(m['featuredUntil']),
    featuredSlots: stringList(m['featuredSlots'])
        .map((s) => enumFrom(MealSlot.values, s, MealSlot.lunch))
        .toList(),
    featuredForFamilyTrips: m['featuredForFamilyTrips'] == true,
    plansThisWeek: toInt(m['plansThisWeek']),
    plansThisWeekWeek: m['plansThisWeekWeek'] as String?,
    pageTaps: toInt(m['pageTaps']),
    ratingAvg: toDouble(m['ratingAvg']),
    pendingFeaturingRequestId: m['pendingFeaturingRequestId'] as String?,
    activeFeaturingRequestId: m['activeFeaturingRequestId'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'ownerId': ownerId,
    'placeId': placeId,
    'cityId': cityId,
    'name': name,
    'nameEn': nameEn,
    'nameAr': nameAr,
    'cuisine': cuisine,
    'phone': phone,
    'location': location,
    'openingHours': openingHours.toMap(),
    'avgVisitMin': avgVisitMin,
    'tags': tags,
    'outdoor': outdoor,
    'familyFriendly': familyFriendly,
    'descriptionEn': descriptionEn,
    'descriptionAr': descriptionAr,
    'featuredUntil': tsFrom(featuredUntil),
    'featuredSlots': featuredSlots.map((s) => s.name).toList(),
    'featuredForFamilyTrips': featuredForFamilyTrips,
    'plansThisWeek': plansThisWeek,
    'plansThisWeekWeek': plansThisWeekWeek,
    'pageTaps': pageTaps,
    'ratingAvg': ratingAvg,
    'pendingFeaturingRequestId': pendingFeaturingRequestId,
    'activeFeaturingRequestId': activeFeaturingRequestId,
  };

  /// The fields an owner is allowed to create or edit. Server-owned stats,
  /// request markers, and campaign state are intentionally omitted.
  Map<String, dynamic> toOwnerMap() => {
    'ownerId': ownerId,
    'placeId': placeId,
    'cityId': cityId,
    'name': name,
    'nameEn': nameEn,
    'nameAr': nameAr,
    'cuisine': cuisine,
    'phone': phone,
    'location': location,
    'openingHours': openingHours.toMap(),
    'avgVisitMin': avgVisitMin,
    'tags': tags,
    'outdoor': outdoor,
    'familyFriendly': familyFriendly,
    'descriptionEn': descriptionEn,
    'descriptionAr': descriptionAr,
  };
}

/// `restaurants/{id}/featuringRequests/{requestId}`
class FeaturingRequest {
  final String id;
  final String restaurantId;
  final String ownerId;
  final int periodDays; // 7, 30, 90
  final List<MealSlot> slots;
  final bool familyTrips;
  final FeaturingStatus status;
  final DateTime? createdAt;

  const FeaturingRequest({
    required this.id,
    required this.restaurantId,
    required this.ownerId,
    required this.periodDays,
    this.slots = const [],
    this.familyTrips = false,
    this.status = FeaturingStatus.pending,
    this.createdAt,
  });

  factory FeaturingRequest.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final m = doc.data() ?? const {};
    return FeaturingRequest(
      id: doc.id,
      restaurantId: doc.reference.parent.parent?.id ?? '',
      ownerId: m['ownerId'] as String? ?? '',
      periodDays: toInt(m['periodDays'], 30),
      slots: stringList(m['slots'])
          .map((s) => enumFrom(MealSlot.values, s, MealSlot.lunch))
          .toList(),
      familyTrips: m['familyTrips'] == true,
      status: enumFrom(
        FeaturingStatus.values,
        m['status'],
        FeaturingStatus.pending,
      ),
      createdAt: dateFrom(m['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'ownerId': ownerId,
    'periodDays': periodDays,
    'slots': slots.map((s) => s.name).toList(),
    'familyTrips': familyTrips,
    'status': status.name,
    'createdAt': createdAt == null
        ? FieldValue.serverTimestamp()
        : tsFrom(createdAt),
  };
}
