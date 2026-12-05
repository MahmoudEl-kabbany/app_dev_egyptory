/// The fixed taste tags users pick (Fig. 2 "Everyone's tastes"). Ids match
/// the `tags` used on places in seed/*.json, so the planner can match them.
class Taste {
  final String id;
  final String en;
  final String ar;
  const Taste(this.id, this.en, this.ar);

  String label(String lang) => lang == 'ar' ? ar : en;
}

abstract final class TasteCatalog {
  static const all = [
    Taste('ancient-history', 'Ancient history', 'تاريخ قديم'),
    Taste('islamic-history', 'Islamic history', 'تاريخ إسلامي'),
    Taste('coptic-history', 'Coptic history', 'تاريخ قبطي'),
    Taste('fatimid', 'Fatimid Cairo', 'القاهرة الفاطمية'),
    Taste('temples', 'Temples', 'معابد'),
    Taste('museums', 'Museums', 'متاحف'),
    Taste('street-food', 'Street food', 'أكل الشارع'),
    Taste('hidden-gems', 'Hidden gems', 'أماكن غير معروفة'),
    Taste('bazaars', 'Bazaars', 'أسواق'),
    Taste('sunsets', 'Sunsets', 'غروب الشمس'),
    Taste('nile', 'The Nile', 'النيل'),
    Taste('photography', 'Photography', 'تصوير'),
    Taste('architecture', 'Architecture', 'عمارة'),
    Taste('night', 'Night outings', 'سهرات'),
    Taste('slow-pace', 'Slow pace', 'إيقاع هادئ'),
  ];

  static final _byId = {for (final t in all) t.id: t};

  /// Label for a tag id; unknown ids are shown as-is.
  static String label(String id, String lang) => _byId[id]?.label(lang) ?? id;
}
