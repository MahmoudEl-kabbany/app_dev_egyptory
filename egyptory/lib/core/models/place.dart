import 'package:cloud_firestore/cloud_firestore.dart';

import '../firestore/converters.dart';
import 'enums.dart';

/// One opening window, minutes since midnight (e.g. 6:00-17:30 = 360-1050).
class OpenWindow {
  final int open;
  final int close;
  const OpenWindow(this.open, this.close);

  factory OpenWindow.fromMap(Map<String, dynamic> m) => OpenWindow(toInt(m['open']), toInt(m['close']));
  Map<String, dynamic> toMap() => {'open': open, 'close': close};
  bool contains(int minute) => minute >= open && minute < close;
}

/// Weekly hours keyed by "mon".."sun". Missing day = closed.
class OpeningHours {
  final Map<String, List<OpenWindow>> week;
  const OpeningHours(this.week);

  static const days = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

  factory OpeningHours.fromMap(Map<String, dynamic> m) => OpeningHours({
        for (final d in days)
          if (m[d] is List)
            d: (m[d] as List).map((w) => OpenWindow.fromMap(mapFrom(w))).toList(),
      });

  Map<String, dynamic> toMap() => {
        for (final e in week.entries) e.key: e.value.map((w) => w.toMap()).toList(),
      };

  /// Is it open at [t] (local time)? Used by the route optimizer (code, not AI).
  bool isOpenAt(DateTime t) {
    final windows = week[days[t.weekday - 1]] ?? const [];
    final minute = t.hour * 60 + t.minute;
    return windows.any((w) => w.contains(minute));
  }
}

/// `places/{placeId}`: monuments, museums, mosques, restaurants...
class Place {
  final String id;
  final String cityId;
  final String nameEn;
  final String nameAr;
  final PlaceType type;
  final List<String> eras; // "pharaonic", "greco-roman", "coptic", "islamic", "modern"
  final List<String> tags; // taste tags: "ancient-history", "street-food", "sunsets", ...
  final GeoPoint location;
  final OpeningHours hours;
  final int avgVisitMin;
  final bool outdoor; // used for heat-aware ordering
  final double ratingAvg;
  final int ratingCount;
  final String? restaurantId; // -> restaurants/{id} when type == restaurant
  final bool featured; // denormalized from restaurants.featuredUntil (Cloud Function / owner flow)
  final String? imageUrl;
  final String? descriptionEn;
  final String? descriptionAr;

  const Place({
    required this.id,
    required this.cityId,
    required this.nameEn,
    required this.nameAr,
    required this.location,
    this.type = PlaceType.other,
    this.eras = const [],
    this.tags = const [],
    this.hours = const OpeningHours({}),
    this.avgVisitMin = 60,
    this.outdoor = false,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.restaurantId,
    this.featured = false,
    this.imageUrl,
    this.descriptionEn,
    this.descriptionAr,
  });

  String name(String lang) => lang == 'ar' ? nameAr : nameEn;

  factory Place.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Place.fromMap(doc.id, doc.data() ?? const {});

  factory Place.fromMap(String id, Map<String, dynamic> m) => Place(
        id: id,
        cityId: m['cityId'] as String? ?? '',
        nameEn: m['nameEn'] as String? ?? id,
        nameAr: m['nameAr'] as String? ?? id,
        type: enumFrom(PlaceType.values, m['type'], PlaceType.other),
        eras: stringList(m['eras']),
        tags: stringList(m['tags']),
        location: geoFrom(m['location']) ?? const GeoPoint(0, 0),
        hours: OpeningHours.fromMap(mapFrom(m['openingHours'])),
        avgVisitMin: toInt(m['avgVisitMin'], 60),
        outdoor: m['outdoor'] == true,
        ratingAvg: toDouble(m['ratingAvg']),
        ratingCount: toInt(m['ratingCount']),
        restaurantId: m['restaurantId'] as String?,
        featured: m['featured'] == true,
        imageUrl: m['imageUrl'] as String?,
        descriptionEn: m['descriptionEn'] as String?,
        descriptionAr: m['descriptionAr'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'cityId': cityId,
        'nameEn': nameEn,
        'nameAr': nameAr,
        'type': type.name,
        'eras': eras,
        'tags': tags,
        'location': location,
        'openingHours': hours.toMap(),
        'avgVisitMin': avgVisitMin,
        'outdoor': outdoor,
        'ratingAvg': ratingAvg,
        'ratingCount': ratingCount,
        'restaurantId': restaurantId,
        'featured': featured,
        'imageUrl': imageUrl,
        'descriptionEn': descriptionEn,
        'descriptionAr': descriptionAr,
      };
}

/// The verified facts the narration is grounded in (proposal section 4C):
/// 3-5 bullets with dates, names, numbers. Written by the team.
class FactCard {
  final List<String> bulletsEn;
  final List<String> bulletsAr;
  final List<String> sources;
  final bool verified; // flip to true once a teammate checked the facts

  const FactCard({
    this.bulletsEn = const [],
    this.bulletsAr = const [],
    this.sources = const [],
    this.verified = false,
  });

  bool get isEmpty => bulletsEn.isEmpty && bulletsAr.isEmpty;

  factory FactCard.fromMap(Map<String, dynamic> m) => FactCard(
        bulletsEn: stringList(m['bulletsEn']),
        bulletsAr: stringList(m['bulletsAr']),
        sources: stringList(m['sources']),
        verified: m['verified'] == true,
      );

  Map<String, dynamic> toMap() => {
        'bulletsEn': bulletsEn,
        'bulletsAr': bulletsAr,
        'sources': sources,
        'verified': verified,
      };
}

/// `places/{placeId}/subElements/{subId}`: a hall, relief, obelisk... the
/// candidate list Snap and Listen sends to Gemini.
class SubElement {
  final String id;
  final String placeId;
  final String nameEn;
  final String nameAr;
  final List<String> hintKeywords; // suggestion chips + matching hints
  final FactCard factCard;

  const SubElement({
    required this.id,
    required this.placeId,
    required this.nameEn,
    required this.nameAr,
    this.hintKeywords = const [],
    this.factCard = const FactCard(),
  });

  String name(String lang) => lang == 'ar' ? nameAr : nameEn;

  factory SubElement.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      SubElement.fromMap(doc.id, doc.reference.parent.parent?.id ?? '', doc.data() ?? const {});

  factory SubElement.fromMap(String id, String placeId, Map<String, dynamic> m) => SubElement(
        id: id,
        placeId: placeId,
        nameEn: m['nameEn'] as String? ?? id,
        nameAr: m['nameAr'] as String? ?? id,
        hintKeywords: stringList(m['hintKeywords']),
        factCard: FactCard.fromMap(mapFrom(m['factCard'])),
      );

  Map<String, dynamic> toMap() => {
        'nameEn': nameEn,
        'nameAr': nameAr,
        'hintKeywords': hintKeywords,
        'factCard': factCard.toMap(),
      };
}
