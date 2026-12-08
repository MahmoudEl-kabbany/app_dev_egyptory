/// The fixed taste tags users pick (Fig. 2 "Everyone's tastes"). Ids match
/// the `tags` used on places in seed/*.json, so the planner can match them.
class Taste {
  final String id;
  final String label;
  const Taste(this.id, this.label);
}

abstract final class TasteCatalog {
  static const all = [
    Taste('ancient-history', 'Ancient history'),
    Taste('islamic-history', 'Islamic history'),
    Taste('coptic-history', 'Coptic history'),
    Taste('fatimid', 'Fatimid Cairo'),
    Taste('temples', 'Temples'),
    Taste('museums', 'Museums'),
    Taste('street-food', 'Street food'),
    Taste('hidden-gems', 'Hidden gems'),
    Taste('bazaars', 'Bazaars'),
    Taste('sunsets', 'Sunsets'),
    Taste('nile', 'The Nile'),
    Taste('photography', 'Photography'),
    Taste('architecture', 'Architecture'),
    Taste('night', 'Night outings'),
    Taste('slow-pace', 'Slow pace'),
  ];

  static final _byId = {for (final t in all) t.id: t};

  /// Label for a tag id; unknown ids are shown as-is. (The app UI is
  /// English only.)
  static String label(String id) => _byId[id]?.label ?? id;
}
