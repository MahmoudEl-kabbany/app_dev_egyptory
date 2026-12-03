import 'package:cloud_firestore/cloud_firestore.dart';

import '../firestore/converters.dart';
import 'enums.dart';

/// `restaurants/{id}`: owned by a restaurantOwner user. Linked to a
/// `places/{placeId}` doc (type restaurant) so it can appear in plans.
class Restaurant {
  final String id;
  final String ownerId;
  final String placeId;
  final String cityId;
  final String name;
  final String? cuisine;
  final String? phone;
  final DateTime? featuredUntil; // null / past = not featured
  final List<MealSlot> featuredSlots;
  final int plansThisWeek; // "how often it appears in plans"
  final int pageTaps;
  final double ratingAvg;

  const Restaurant({
    required this.id,
    required this.ownerId,
    required this.placeId,
    required this.cityId,
    required this.name,
    this.cuisine,
    this.phone,
    this.featuredUntil,
    this.featuredSlots = const [],
    this.plansThisWeek = 0,
    this.pageTaps = 0,
    this.ratingAvg = 0,
  });

  bool get isFeaturedNow => featuredUntil != null && featuredUntil!.isAfter(DateTime.now());

  factory Restaurant.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Restaurant.fromMap(doc.id, doc.data() ?? const {});

  factory Restaurant.fromMap(String id, Map<String, dynamic> m) => Restaurant(
        id: id,
        ownerId: m['ownerId'] as String? ?? '',
        placeId: m['placeId'] as String? ?? '',
        cityId: m['cityId'] as String? ?? '',
        name: m['name'] as String? ?? '',
        cuisine: m['cuisine'] as String?,
        phone: m['phone'] as String?,
        featuredUntil: dateFrom(m['featuredUntil']),
        featuredSlots: stringList(m['featuredSlots'])
            .map((s) => enumFrom(MealSlot.values, s, MealSlot.lunch))
            .toList(),
        plansThisWeek: toInt(m['plansThisWeek']),
        pageTaps: toInt(m['pageTaps']),
        ratingAvg: toDouble(m['ratingAvg']),
      );

  Map<String, dynamic> toMap() => {
        'ownerId': ownerId,
        'placeId': placeId,
        'cityId': cityId,
        'name': name,
        'cuisine': cuisine,
        'phone': phone,
        'featuredUntil': tsFrom(featuredUntil),
        'featuredSlots': featuredSlots.map((s) => s.name).toList(),
        'plansThisWeek': plansThisWeek,
        'pageTaps': pageTaps,
        'ratingAvg': ratingAvg,
      };
}

/// `restaurants/{id}/featuringRequests/{requestId}`
class FeaturingRequest {
  final String id;
  final String restaurantId;
  final String ownerId;
  final int periodDays; // 7, 30, 90
  final List<MealSlot> slots;
  final FeaturingStatus status;
  final DateTime? createdAt;

  const FeaturingRequest({
    required this.id,
    required this.restaurantId,
    required this.ownerId,
    required this.periodDays,
    this.slots = const [],
    this.status = FeaturingStatus.pending,
    this.createdAt,
  });

  factory FeaturingRequest.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? const {};
    return FeaturingRequest(
      id: doc.id,
      restaurantId: doc.reference.parent.parent?.id ?? '',
      ownerId: m['ownerId'] as String? ?? '',
      periodDays: toInt(m['periodDays'], 30),
      slots: stringList(m['slots']).map((s) => enumFrom(MealSlot.values, s, MealSlot.lunch)).toList(),
      status: enumFrom(FeaturingStatus.values, m['status'], FeaturingStatus.pending),
      createdAt: dateFrom(m['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'ownerId': ownerId,
        'periodDays': periodDays,
        'slots': slots.map((s) => s.name).toList(),
        'status': status.name,
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : tsFrom(createdAt),
      };
}
