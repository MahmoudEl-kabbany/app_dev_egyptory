import '../../../../core/theme/app_colors.dart';
import 'scene_kit.dart';

/// OWNER: Rana Ali. The two landmark drawings the city posters use: Giza's
/// pyramids and Sphinx, and Dendera's Hathor columns for Qena. Places show
/// their real photo (place_photo.dart); these are only the posters' art.
typedef LandmarkDraw = void Function(SceneKit k);

final Map<String, LandmarkDraw> landmarks = {
  'giza-pyramids': _gizaPyramids,
  'qena-dendera-temple': _dendera,
};

const _n = AppColors.nileNavy, _m = AppColors.midNavy, _l = AppColors.lapisBlue;
const _g = AppColors.sunGold, _d = AppColors.deepGold, _pg = AppColors.goldLight;

/// The three pyramids and the Sphinx against the sunset.
void _gizaPyramids(SceneKit k) {
  k.sky(_g);
  k.circle(0.05, 0.5, 0.34, _pg);
  k.poly([(-0.75, 0.12), (-0.1, 0.12), (-0.42, 0.58)], _m);
  k.poly([(-0.32, 0.12), (0.42, 0.12), (0.05, 0.64)], _n);
  k.poly([(0.05, 0.64), (0.42, 0.12), (0.18, 0.12)], _m);
  k.poly([(0.36, 0.12), (0.76, 0.12), (0.56, 0.38)], _m);
  k.ground(0, 0.13, _d);
  k.ground(0, 0.08, _g);
  k.ripples([(-1.1, 0.04), (0.2, 0.03), (0.7, 0.05)], _d, length: 0.2);
  // The Sphinx in front: body, paws, head and nemes.
  k.block(-0.66, 0.06, -0.2, 0.2, _d);
  k.block(-0.66, 0.06, -0.2, 0.08, _n);
  k.block(-0.2, 0.06, 0.04, 0.11, _d);
  k.poly([(-0.33, 0.36), (-0.11, 0.36), (-0.1, 0.18), (-0.34, 0.18)], _d);
  for (final y in [0.22, 0.26, 0.3]) {
    k.block(-0.335, y, -0.105, y + 0.012, _g);
  }
  k.oval(-0.22, 0.29, 0.1, 0.14, _g);
  k.circle(-0.24, 0.3, 0.008, _n);
  k.circle(-0.2, 0.3, 0.008, _n);
  k.block(-0.31, 0.34, -0.13, 0.36, _g);
}

/// Dendera: the Hathor columns, each topped with the goddess's face, under the
/// night sky of the zodiac ceiling.
void _dendera(SceneKit k) {
  k.sky(_n);
  k.stars(fraction: 0.4);
  k.circle(-0.55, 0.86, 0.05, _pg);
  k.ground(0, 0.06, _d);
  k.block(-0.5, 0.06, 0.5, 0.1, _g);
  k.block(-0.5, 0.66, 0.5, 0.74, _g);
  k.block(-0.5, 0.64, 0.5, 0.66, _d);
  for (final x in [-0.3, 0.0, 0.3]) {
    k.block(x - 0.06, 0.1, x + 0.06, 0.42, _g);
    k.block(x + 0.025, 0.1, x + 0.06, 0.42, _d);
    k.block(x - 0.11, 0.42, x + 0.11, 0.64, _g);
    // Hathor: a wide face framed by the curling wig.
    k.oval(x - 0.075, 0.5, 0.05, 0.14, _l);
    k.oval(x + 0.075, 0.5, 0.05, 0.14, _l);
    k.oval(x, 0.52, 0.11, 0.14, _pg);
    k.circle(x - 0.025, 0.54, 0.008, _n);
    k.circle(x + 0.025, 0.54, 0.008, _n);
    k.block(x - 0.08, 0.6, x + 0.08, 0.64, _d);
  }
}
