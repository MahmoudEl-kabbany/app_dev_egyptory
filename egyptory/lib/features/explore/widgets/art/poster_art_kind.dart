import '../../../../core/models/models.dart';

/// OWNER: Rana Ali. The flat illustrated scenes used for places and cities
/// (hub hero, theme circles, place cards, the Explore posters strip, the place
/// page header). Drawn in code by `PlaceArt`, no photos.
enum PosterArtKind {
  /// Gold ground, pale-gold sun, navy minaret with a gold window.
  minaret(darkSky: false),

  /// Pale sky, white church/fortress with crenellations, small sun, blue water.
  coptic(darkSky: false),

  /// Navy night, pale-gold moon, gold pyramid with a darker side, blue hill.
  pyramids(darkSky: true),

  /// Navy sky, pale moon, gold columns on a gold base (lower 60% only).
  temple(darkSky: true),

  /// Gold sky and sun, blue water, navy felucca sail, a palm.
  nile(darkSky: false),

  /// Navy sky with a gold building front and steps.
  museum(darkSky: true),

  /// Gold ground with navy arches.
  market(darkSky: false);

  const PosterArtKind({required this.darkSky});

  /// Whether the top of the scene is navy (white text reads on it).
  final bool darkSky;
}

const _islamicTags = {'islamic', 'islamic-history', 'fatimid'};
const _islamicEras = {'islamic', 'fatimid'};
const _copticTags = {'coptic', 'coptic-history', 'old-cairo'};
const _marketTags = {'market', 'souk', 'bazaars'};
const _nileTags = {'nile', 'corniche', 'felucca'};
const _ancientTags = {'pharaonic', 'ancient-history', 'ptolemaic', 'tombs', 'temple', 'temples'};
const _ancientEras = {'pharaonic', 'old-kingdom', 'middle-kingdom', 'new-kingdom', 'ptolemaic'};

String _norm(String s) => s.trim().toLowerCase();

/// The scene for a place. First match wins:
///
/// 1. coptic tags or the coptic era -> coptic
/// 2. islamic / fatimid tags, or an islamic / fatimid MAIN era (the first one) -> minaret
/// 3. type museum -> museum
/// 4. type market, or a market / souk tag -> market
/// 5. nile / corniche / felucca tags -> nile
/// 6. a `pyramids` tag, or "pyramid" in the English name -> pyramids
/// 7. pharaonic / ancient / ptolemaic / tombs / temple tags or eras -> temple
/// 8. otherwise by type.
///
/// Coptic is checked before Islamic and only the main era counts for Islamic,
/// because the seed gives Ben Ezra a `fatimid` era and Luxor Temple a later
/// `islamic` era (its mosque); neither should get a minaret.
PosterArtKind artFor(Place place) {
  final tags = {for (final t in place.tags) _norm(t)};
  final eras = [for (final e in place.eras) _norm(e)];
  final mainEra = eras.isEmpty ? null : eras.first;
  if (tags.any(_copticTags.contains) || eras.contains('coptic')) return PosterArtKind.coptic;
  if (tags.any(_islamicTags.contains) || _islamicEras.contains(mainEra)) return PosterArtKind.minaret;
  if (place.type == PlaceType.museum) return PosterArtKind.museum;
  if (place.type == PlaceType.market || tags.any(_marketTags.contains)) return PosterArtKind.market;
  if (tags.any(_nileTags.contains)) return PosterArtKind.nile;
  if (tags.contains('pyramids') || place.nameEn.toLowerCase().contains('pyramid')) return PosterArtKind.pyramids;
  if (tags.any(_ancientTags.contains) || eras.any(_ancientEras.contains)) return PosterArtKind.temple;
  return switch (place.type) {
    PlaceType.mosque => PosterArtKind.minaret,
    PlaceType.church => PosterArtKind.coptic,
    PlaceType.temple => PosterArtKind.temple,
    PlaceType.museum => PosterArtKind.museum,
    PlaceType.market || PlaceType.restaurant || PlaceType.cafe => PosterArtKind.market,
    PlaceType.nature || PlaceType.viewpoint => PosterArtKind.nile,
    PlaceType.monument || PlaceType.other => PosterArtKind.pyramids,
  };
}

/// The scene for a city (hub hero, Explore posters strip).
PosterArtKind artForCity(String cityId) => switch (cityId) {
      'cairo' || 'giza' => PosterArtKind.pyramids,
      'luxor' || 'qena' => PosterArtKind.temple,
      'aswan' || 'alexandria' => PosterArtKind.nile,
      _ => PosterArtKind.pyramids,
    };
