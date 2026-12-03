import 'package:cloud_firestore/cloud_firestore.dart';

import '../firestore/converters.dart';

/// `cities/{cityId}`: one per governorate (27). Seeded from seed/cities.json.
/// The ID is a lowercase slug: "cairo", "luxor", "alexandria", ...
class City {
  final String id;
  final String nameEn;
  final String nameAr;
  final GeoPoint center;
  final double zoom; // map zoom used when "tap a city to zoom in"
  final String? posterAsset; // assets/images/posters/<id>.png (Rana)
  final bool featured; // shown in "Featured posters" strip
  final int order;

  const City({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.center,
    this.zoom = 12,
    this.posterAsset,
    this.featured = false,
    this.order = 0,
  });

  String name(String lang) => lang == 'ar' ? nameAr : nameEn;

  factory City.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      City.fromMap(doc.id, doc.data() ?? const {});

  factory City.fromMap(String id, Map<String, dynamic> m) => City(
        id: id,
        nameEn: m['nameEn'] as String? ?? id,
        nameAr: m['nameAr'] as String? ?? id,
        center: geoFrom(m['center']) ?? const GeoPoint(26.8, 30.8),
        zoom: toDouble(m['zoom'], 12),
        posterAsset: m['posterAsset'] as String?,
        featured: m['featured'] == true,
        order: toInt(m['order']),
      );

  Map<String, dynamic> toMap() => {
        'nameEn': nameEn,
        'nameAr': nameAr,
        'center': center,
        'zoom': zoom,
        'posterAsset': posterAsset,
        'featured': featured,
        'order': order,
      };
}
