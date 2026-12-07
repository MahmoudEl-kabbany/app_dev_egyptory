import '../../../../core/theme/app_colors.dart';
import 'poster_art_kind.dart';
import 'scene_kit.dart';

/// OWNER: Rana Ali. The seven generic scenes: the theme circles, and the
/// fallback for a place that has no landmark drawing of its own yet.
void drawKindScene(SceneKit k, PosterArtKind kind) => switch (kind) {
      PosterArtKind.minaret => _minaret(k),
      PosterArtKind.coptic => _coptic(k),
      PosterArtKind.pyramids => _pyramids(k),
      PosterArtKind.temple => _temple(k),
      PosterArtKind.nile => _nile(k),
      PosterArtKind.museum => _museum(k),
      PosterArtKind.market => _market(k),
    };

const _n = AppColors.nileNavy, _l = AppColors.lapisBlue, _g = AppColors.sunGold, _d = AppColors.deepGold;
const _pg = AppColors.goldLight, _s = AppColors.skyTint, _w = AppColors.white;

void _minaret(SceneKit k) {
  k.sky(_g);
  k.circle(-0.22, 0.62, 0.26, _pg);
  k.ground(0, 0.07, _n);
  const x = 0.12;
  k.block(x - 0.09, 0, x + 0.09, 0.62, _n);
  k.block(x - 0.17, 0.62, x + 0.17, 0.67, _n);
  k.block(x - 0.06, 0.67, x + 0.06, 0.84, _n);
  k.poly([(x - 0.075, 0.84), (x + 0.075, 0.84), (x, 0.97)], _n);
  k.arch(x, 0.025, 0.26, 0.40, _g);
  k.block(x - 0.015, 0.72, x + 0.015, 0.78, _g);
}

void _coptic(SceneKit k) {
  k.sky(_s);
  k.circle(0.36, 0.80, 0.08, _g);
  k.block(-0.34, 0.12, 0.34, 0.46, _w);
  k.block(0.22, 0.12, 0.34, 0.46, AppColors.borderStrong);
  for (var x = -0.34; x < 0.3; x += 0.09) {
    k.block(x, 0.46, x + 0.05, 0.51, _w);
  }
  for (final x in [-0.44, 0.28]) {
    k.block(x, 0.12, x + 0.16, 0.60, _w);
    k.block(x + 0.11, 0.12, x + 0.16, 0.60, AppColors.borderStrong);
    k.block(x, 0.60, x + 0.045, 0.65, _w);
    k.block(x + 0.115, 0.60, x + 0.16, 0.65, _w);
    k.block(x + 0.065, 0.42, x + 0.095, 0.52, _n);
  }
  k.circle(0, 0.46, 0.11, _w);
  k.block(-0.008, 0.57, 0.008, 0.68, _n);
  k.block(-0.035, 0.63, 0.035, 0.645, _n);
  k.arch(0, 0.055, 0.12, 0.25, _n);
  k.ground(0, 0.13, _l);
  k.ripples([(-0.3, 0.07), (0.05, 0.04), (0.32, 0.08)], _w.withValues(alpha: 0.7));
}

void _pyramids(SceneKit k) {
  k.sky(_n);
  k.stars(fraction: 0.55);
  k.circle(0.30, 0.72, 0.16, _pg);
  k.oval(-0.48, 0.02, 1.1, 0.5, _l);
  k.poly([(-0.42, 0.06), (0.5, 0.06), (0.02, 0.62)], _g);
  k.poly([(0.14, 0.06), (0.5, 0.06), (0.02, 0.62)], _d);
  k.ground(0, 0.065, _d);
}

void _temple(SceneKit k) {
  k.sky(_n);
  k.stars(fraction: 0.45);
  k.circle(-0.34, 0.80, 0.11, _pg);
  k.ground(0, 0.04, _d);
  k.block(-0.5, 0.04, 0.5, 0.10, _g);
  for (final x in [-0.36, -0.18, 0.0, 0.18, 0.36]) {
    k.block(x - 0.05, 0.10, x + 0.05, 0.46, _g);
    k.block(x + 0.02, 0.10, x + 0.05, 0.46, _d);
    k.block(x - 0.07, 0.46, x + 0.07, 0.50, _g);
  }
  k.block(-0.46, 0.50, 0.46, 0.57, _g);
}

void _nile(SceneKit k) {
  k.sky(_g);
  k.circle(0.25, 0.66, 0.20, _pg);
  k.ground(0, 0.30, _l);
  k.ground(0.25, 0.30, _d);
  k.ripples([(-0.46, 0.14), (-0.1, 0.08), (0.3, 0.16), (0.5, 0.05)], _s.withValues(alpha: 0.8), length: 0.14);
  k.poly([(-0.10, 0.32), (0.36, 0.32), (0.28, 0.23), (-0.04, 0.23)], _n);
  k.block(0.11, 0.32, 0.125, 0.80, _n);
  k.poly([(0.13, 0.82), (0.40, 0.36), (0.0, 0.38)], _n);
  k.palm(-0.40, 0.26, 0.52, _n);
}

void _museum(SceneKit k) {
  k.sky(_n);
  k.stars(fraction: 0.4);
  k.ground(0, 0.04, _d);
  k.block(-0.52, 0.04, 0.52, 0.08, _g);
  k.block(-0.48, 0.08, 0.48, 0.12, _d);
  k.block(-0.44, 0.12, 0.44, 0.16, _g);
  k.block(-0.40, 0.16, 0.40, 0.44, AppColors.midNavy);
  for (final x in [-0.32, -0.16, 0.0, 0.16, 0.32]) {
    k.block(x - 0.04, 0.16, x + 0.04, 0.44, _g);
  }
  k.block(-0.44, 0.44, 0.44, 0.50, _g);
  k.poly([(-0.46, 0.50), (0.46, 0.50), (0.0, 0.68)], _g);
  k.poly([(-0.32, 0.53), (0.32, 0.53), (0.0, 0.64)], _d);
}

void _market(SceneKit k) {
  k.sky(_g);
  k.circle(-0.30, 0.74, 0.13, _pg);
  k.ground(0, 0.56, _n);
  final reach = (k.r.width / 2) / k.u + 0.3;
  for (var x = 0.0; x <= reach; x += 0.3) {
    for (final sx in x == 0 ? [0.0] : [x, -x]) {
      k.arch(sx, 0.1, 0.06, 0.34, _pg);
      k.circle(sx, 0.28, 0.025, _g);
    }
  }
  for (var x = -0.3; x <= 0.3; x += 0.6) {
    k.circle(x, 0.56, 0.07, _n);
  }
}
