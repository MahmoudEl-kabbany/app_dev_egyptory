import 'package:flutter/material.dart';

import '../../../core/models/models.dart';
import 'art/place_art.dart';
import 'art/poster_art_kind.dart';

/// OWNER: Rana Ali. The places that have a real photo in `assets/images/`:
/// `place_<id>.jpg` (1200 px, page header) and `place_<id>_card.jpg` (700 px,
/// hub card). Wikimedia Commons photos, each checked to show that exact place;
/// authors and licenses are in CREDITS.md. The six restaurants' photos are NOT
/// free-licensed: they are for the course demo only (see CREDITS.md).
const Set<String> placesWithPhoto = {
  'cairo-egyptian-museum', 'cairo-khan-el-khalili', 'cairo-al-azhar', 'cairo-muizz-street',
  'cairo-citadel', 'cairo-hanging-church', 'cairo-abou-tarek', 'cairo-beit-el-suhaymi',
  'cairo-islamic-ceramics-museum', 'cairo-coptic-museum', 'cairo-ben-ezra-synagogue',
  'giza-pyramids', 'giza-saqqara-step-pyramid', 'giza-dahshur-pyramids',
  'luxor-karnak', 'luxor-temple', 'luxor-valley-of-kings', 'luxor-hatshepsut-temple',
  'luxor-museum', 'luxor-corniche', 'luxor-souk', 'luxor-felucca', 'luxor-medinet-habu',
  'luxor-ramesseum', 'luxor-tombs-of-the-nobles', 'luxor-esna-temple',
  'luxor-mummification-museum', 'qena-dendera-temple',
  'alexandria-qaitbay-citadel', 'alexandria-bibliotheca', 'alexandria-pompeys-pillar',
  'alexandria-kom-el-shoqafa', 'alexandria-montazah-gardens',
  'aswan-philae', 'aswan-unfinished-obelisk', 'aswan-nubian-museum', 'aswan-elephantine', 'aswan-high-dam',
  'cairo-felfela', 'cairo-abou-haidar', 'giza-khufus', 'giza-andrea-mariouteya', 'luxor-sofra', 'luxor-nile-terrace',
};

/// The asset path of [placeId]'s photo ([card] for the smaller card size), or
/// null when it has none.
String? placePhotoAsset(String placeId, {bool card = false}) =>
    placesWithPhoto.contains(placeId) ? 'assets/images/place_$placeId${card ? '_card' : ''}.jpg' : null;

/// The place's real photo, cover-fitted. A place with no photo (or one that
/// fails to load) shows its kind's flat scene instead.
class PlacePhoto extends StatelessWidget {
  const PlacePhoto(this.place, {super.key, this.card = false});

  final Place place;

  /// Use the 700 px card file instead of the 1200 px header file.
  final bool card;

  @override
  Widget build(BuildContext context) {
    final fallback = PlaceArt(artFor(place));
    final asset = placePhotoAsset(place.id, card: card);
    if (asset == null) return fallback;
    return Image.asset(
      asset,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      cacheWidth: card ? 700 : null,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
