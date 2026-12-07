import 'package:flutter/widgets.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../widgets/art/place_art.dart';
import '../widgets/art/poster_art_kind.dart';

/// OWNER: Rana Ali. Each city's own poster: the illustrated scene and text
/// colours used in the "Featured posters" strip (Main.dc.html) and the city
/// hub's hero. The original four (Cairo, Alexandria, Luxor, Aswan) use the
/// shared [PosterArt] scenes; Giza and Qena get their landmark drawing (the
/// Pyramids with the Sphinx, Dendera's Hathor columns) so no two cities share a
/// poster. A city without an entry gets [defaultPosterLook].
class PosterLook {
  const PosterLook(PosterArtStyle this.art, {this.nameColor = AppColors.white, this.arabicColor = AppColors.white})
      : landmark = null,
        nameFade = false,
        landmarkKind = PosterArtKind.pyramids;

  /// The landmark drawing of the place [landmark] (a place id in the seed).
  const PosterLook.landmark(
    String this.landmark,
    this.landmarkKind, {
    this.nameColor = AppColors.white,
    this.arabicColor = AppColors.white,
    this.nameFade = false,
  }) : art = null;

  final PosterArtStyle? art;
  final String? landmark;
  final PosterArtKind landmarkKind;

  /// Colour of the big English name at the bottom.
  final Color nameColor;

  /// Colour of the Arabic name at the top.
  final Color arabicColor;

  /// A navy fade at the bottom of the poster, for a white name over a busy scene.
  final bool nameFade;

  /// The poster's scene, filling its box.
  Widget scene() => art != null ? PosterArt(style: art!) : PlaceArt.landmark(landmark!, landmarkKind);
}

const PosterLook defaultPosterLook = PosterLook(PosterArtStyle.pyramids, nameColor: AppColors.nileNavy);

const Map<String, PosterLook> posterLooks = {
  'cairo': PosterLook(PosterArtStyle.pyramids, nameColor: AppColors.nileNavy),
  'giza': PosterLook.landmark('giza-pyramids', PosterArtKind.pyramids, nameColor: AppColors.nileNavy, arabicColor: AppColors.nileNavy),
  'luxor': PosterLook(PosterArtStyle.temple),
  'qena': PosterLook.landmark('qena-dendera-temple', PosterArtKind.temple, nameFade: true),
  'alexandria': PosterLook(PosterArtStyle.citadel, arabicColor: AppColors.nileNavy),
  'aswan': PosterLook(PosterArtStyle.nile, arabicColor: AppColors.nileNavy),
};

/// The poster look of [cityId].
PosterLook posterLookFor(String cityId) => posterLooks[cityId] ?? defaultPosterLook;
