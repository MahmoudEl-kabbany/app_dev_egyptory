import 'package:flutter/painting.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';

/// OWNER: Rana Ali. Which illustrated scene and text colours a city's poster
/// uses in the "Featured posters" strip (Main.dc.html). The scenes are drawn in
/// code by [PosterArt], so no image assets are needed. A city without an entry
/// gets [defaultPosterLook].
class PosterLook {
  const PosterLook(this.art, {this.nameColor = AppColors.white, this.arabicColor = AppColors.white});

  final PosterArtStyle art;

  /// Colour of the big English name at the bottom.
  final Color nameColor;

  /// Colour of the Arabic name at the top.
  final Color arabicColor;
}

const PosterLook defaultPosterLook = PosterLook(PosterArtStyle.pyramids, nameColor: AppColors.nileNavy);

const Map<String, PosterLook> posterLooks = {
  'cairo': PosterLook(PosterArtStyle.pyramids, nameColor: AppColors.nileNavy),
  'giza': PosterLook(PosterArtStyle.pyramids, nameColor: AppColors.nileNavy),
  'luxor': PosterLook(PosterArtStyle.temple),
  'alexandria': PosterLook(PosterArtStyle.citadel, arabicColor: AppColors.nileNavy),
  'aswan': PosterLook(PosterArtStyle.nile, arabicColor: AppColors.nileNavy),
};
