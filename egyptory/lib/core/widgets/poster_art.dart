import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Which fallback illustration to draw when a city or place has no poster
/// image yet. Drawn in code with the brand colours, so no asset is needed.
enum PosterArtStyle {
  /// Lapis sky, gold sun and sandstone columns (Luxor, Karnak).
  temple,

  /// Navy night, pale moon and gold pyramids (Cairo, Giza).
  pyramids,

  /// Gold sunset, Nile and a felucca sail (Aswan, Nile).
  nile,

  /// Welcome screen: Giza pyramids at dusk with dunes in front.
  pyramidsDusk,

  /// Onboarding header: felucca and palm on the Nile at dawn (Aswan).
  nileDawn,

  /// Sign-up header: Qaitbay Citadel (Alexandria) on a sky-tint sky.
  citadel,
}

/// Illustrated fallback poster art. Fills its parent and crops like
/// `preserveAspectRatio="slice"` in the wireframes.
class PosterArt extends StatelessWidget {
  const PosterArt({super.key, this.style = PosterArtStyle.temple});

  final PosterArtStyle style;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          painter: _PosterArtPainter(style),
          size: Size.infinite,
        ),
      );
}

class _PosterArtPainter extends CustomPainter {
  _PosterArtPainter(this.style);

  final PosterArtStyle style;

  // Artboard (matches the wireframe SVGs).
  static const _w = 300.0;
  static const _h = 400.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final s = math.max(size.width / _w, size.height / _h);
    canvas.translate((size.width - _w * s) / 2, (size.height - _h * s) / 2);
    canvas.scale(s);
    switch (style) {
      case PosterArtStyle.temple:
        _temple(canvas);
      case PosterArtStyle.pyramids:
        _pyramids(canvas);
      case PosterArtStyle.nile:
        _nile(canvas);
      case PosterArtStyle.pyramidsDusk:
        _pyramidsDusk(canvas);
      case PosterArtStyle.nileDawn:
        _nileDawn(canvas);
      case PosterArtStyle.citadel:
        _citadel(canvas);
    }
  }

  Paint _fill(Color c) => Paint()..color = c;

  void _temple(Canvas canvas) {
    canvas.drawRect(const Rect.fromLTWH(0, 0, _w, _h), _fill(AppColors.lapisBlue));
    canvas.drawCircle(const Offset(150, 118), 62, _fill(AppColors.sunGold));
    canvas.drawRect(const Rect.fromLTWH(0, 322, _w, 78), _fill(AppColors.nileNavy));

    final lines = Paint()
      ..color = AppColors.nileNavy.withValues(alpha: 0.35)
      ..strokeWidth = 1.5;
    for (final x in const [14.0, 92.0, 170.0, 248.0]) {
      // capital
      final cap = Path()
        ..moveTo(x - 8, 178)
        ..cubicTo(x - 8, 162, x + 4, 154, x + 20, 154)
        ..cubicTo(x + 36, 154, x + 48, 162, x + 48, 178)
        ..close();
      canvas.drawPath(cap, _fill(AppColors.deepGold));
      // shaft, fluting, band, base
      canvas.drawRect(Rect.fromLTWH(x, 178, 40, 142), _fill(AppColors.goldMid));
      for (final dx in const [10.0, 20.0, 30.0]) {
        canvas.drawLine(Offset(x + dx, 178), Offset(x + dx, 320), lines);
      }
      canvas.drawRect(Rect.fromLTWH(x, 198, 40, 7), _fill(AppColors.lapisBlue));
      canvas.drawRect(Rect.fromLTWH(x - 4, 316, 48, 9), _fill(AppColors.deepGold));
    }
    // lintel
    canvas.drawRect(const Rect.fromLTWH(0, 146, _w, 24), _fill(AppColors.deepGold));
    canvas.drawRect(const Rect.fromLTWH(0, 146, _w, 7), _fill(AppColors.sunGold));
  }

  void _pyramids(Canvas canvas) {
    canvas.drawRect(const Rect.fromLTWH(0, 0, _w, _h), _fill(AppColors.nileNavy));
    // stars
    final star = _fill(AppColors.white.withValues(alpha: 0.8));
    for (final p in const [Offset(30, 60), Offset(88, 34), Offset(250, 70), Offset(60, 150), Offset(278, 20)]) {
      canvas.drawCircle(p, 2, star);
    }
    canvas.drawCircle(const Offset(205, 150), 52, _fill(AppColors.goldLight));
    // far pyramid
    canvas.drawPath(
      Path()
        ..moveTo(10, 330)
        ..lineTo(100, 225)
        ..lineTo(190, 330)
        ..close(),
      _fill(const Color(0xFF2B4F9E)),
    );
    // main pyramid, lit and shaded faces
    canvas.drawPath(
      Path()
        ..moveTo(80, 330)
        ..lineTo(175, 175)
        ..lineTo(175, 330)
        ..close(),
      _fill(AppColors.sunGold),
    );
    canvas.drawPath(
      Path()
        ..moveTo(175, 175)
        ..lineTo(270, 330)
        ..lineTo(175, 330)
        ..close(),
      _fill(const Color(0xFFC98A00)),
    );
    // dunes
    canvas.drawRect(const Rect.fromLTWH(0, 322, _w, 78), _fill(AppColors.deepGold));
    canvas.drawPath(
      Path()
        ..moveTo(0, 350)
        ..quadraticBezierTo(90, 328, 180, 352)
        ..quadraticBezierTo(250, 368, 300, 346)
        ..lineTo(300, 400)
        ..lineTo(0, 400)
        ..close(),
      _fill(const Color(0xFFB87F00)),
    );
  }

  void _nile(Canvas canvas) {
    canvas.drawRect(const Rect.fromLTWH(0, 0, _w, _h), _fill(AppColors.sunGold));
    canvas.drawCircle(const Offset(215, 170), 48, _fill(AppColors.goldLight));
    // distant bank
    canvas.drawRect(const Rect.fromLTWH(0, 258, _w, 14), _fill(AppColors.deepGold));
    // water
    canvas.drawRect(const Rect.fromLTWH(0, 272, _w, 128), _fill(AppColors.lapisBlue));
    final ripple = Paint()
      ..color = AppColors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final y in const [320.0, 350.0, 378.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(30, y)
          ..quadraticBezierTo(55, y - 8, 80, y)
          ..quadraticBezierTo(105, y + 8, 130, y),
        ripple,
      );
    }
    // felucca
    canvas.drawPath(
      Path()
        ..moveTo(150, 210)
        ..lineTo(150, 300)
        ..lineTo(210, 300)
        ..close(),
      _fill(AppColors.white),
    );
    canvas.drawPath(
      Path()
        ..moveTo(120, 304)
        ..lineTo(235, 304)
        ..lineTo(215, 326)
        ..lineTo(140, 326)
        ..close(),
      _fill(AppColors.nileNavy),
    );
    // palm trunk and fronds
    final trunk = Paint()
      ..color = AppColors.nileNavy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(48, 262)
        ..quadraticBezierTo(52, 210, 50, 175),
      trunk,
    );
    for (final end in const [Offset(8, 200), Offset(30, 168), Offset(92, 190), Offset(72, 165)]) {
      canvas.drawPath(
        Path()
          ..moveTo(50, 176)
          ..quadraticBezierTo((50 + end.dx) / 2, end.dy - 18, end.dx, end.dy),
        trunk..strokeWidth = 4,
      );
    }
  }

  // ---- Wireframe scenes (Welcome, Sign up, Onboarding) -------------------------

  void _pyramidsDusk(Canvas canvas) {
    canvas.drawRect(const Rect.fromLTWH(0, 0, _w, _h), _fill(AppColors.nileNavy));
    final star = _fill(AppColors.white.withValues(alpha: 0.85));
    for (final (x, y, r) in const [
      (30.0, 70.0, 1.6), (82.0, 40.0, 1.3), (128.0, 84.0, 1.5), (262.0, 56.0, 1.6),
      (280.0, 120.0, 1.2), (176.0, 36.0, 1.4), (52.0, 130.0, 1.2),
    ]) {
      canvas.drawCircle(Offset(x, y), r, star);
    }
    canvas.drawCircle(const Offset(215, 165), 56, _fill(AppColors.goldLight));
    canvas.drawPath(
      Path()..moveTo(10, 330)..lineTo(110, 232)..lineTo(210, 330)..close(),
      _fill(const Color(0xFF2A4F9E)),
    );
    canvas.drawPath(Path()..moveTo(60, 340)..lineTo(165, 195)..lineTo(270, 340)..close(), _fill(AppColors.sunGold));
    canvas.drawPath(Path()..moveTo(165, 195)..lineTo(270, 340)..lineTo(165, 340)..close(), _fill(const Color(0xFFC98A00)));
    canvas.drawPath(
      Path()
        ..moveTo(0, 320)
        ..cubicTo(60, 298, 120, 332, 180, 314)
        ..cubicTo(230, 300, 270, 320, 300, 310)
        ..lineTo(300, 400)
        ..lineTo(0, 400)
        ..close(),
      _fill(AppColors.deepGold),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 354)
        ..cubicTo(80, 338, 140, 368, 220, 348)
        ..cubicTo(260, 338, 280, 352, 300, 348)
        ..lineTo(300, 400)
        ..lineTo(0, 400)
        ..close(),
      _fill(const Color(0xFFB87F00)),
    );
  }

  void _nileDawn(Canvas canvas) {
    canvas.drawRect(const Rect.fromLTWH(0, 0, _w, _h), _fill(AppColors.sunGold));
    canvas.drawCircle(const Offset(222, 192), 46, _fill(AppColors.goldLight));
    canvas.drawPath(
      Path()
        ..moveTo(0, 252)
        ..cubicTo(50, 228, 100, 248, 150, 238)
        ..cubicTo(210, 226, 260, 246, 300, 238)
        ..lineTo(300, 262)
        ..lineTo(0, 262)
        ..close(),
      _fill(AppColors.deepGold),
    );
    canvas.drawRect(const Rect.fromLTWH(0, 250, _w, 150), _fill(AppColors.lapisBlue));
    final ripple = Paint()
      ..color = AppColors.skyTint.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final (x, y) in const [(20.0, 292.0), (180.0, 312.0), (60.0, 352.0), (200.0, 364.0)]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + 15, y - 8, x + 30, y)
          ..quadraticBezierTo(x + 45, y + 8, x + 60, y),
        ripple,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(70, 312)
        ..lineTo(222, 312)
        ..quadraticBezierTo(202, 338, 162, 338)
        ..lineTo(100, 338)
        ..quadraticBezierTo(80, 332, 70, 312)
        ..close(),
      _fill(AppColors.nileNavy),
    );
    canvas.drawLine(
      const Offset(142, 312),
      const Offset(142, 192),
      Paint()
        ..color = AppColors.nileNavy
        ..strokeWidth = 3,
    );
    canvas.drawPath(Path()..moveTo(142, 198)..lineTo(142, 308)..lineTo(216, 308)..close(), _fill(AppColors.white));
    canvas.drawPath(Path()..moveTo(142, 216)..lineTo(142, 308)..lineTo(98, 308)..close(), _fill(AppColors.skyTint));
    final trunk = Paint()
      ..color = AppColors.nileNavy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    canvas.drawPath(Path()..moveTo(36, 252)..relativeQuadraticBezierTo(6, -30, 2, -62), trunk);
    final frond = Paint()
      ..color = AppColors.nileNavy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (final (cx, cy, dx, dy) in const [
      (-26.0, -6.0, -34.0, 12.0), (-10.0, -24.0, -30.0, -20.0), (10.0, -24.0, 32.0, -18.0), (26.0, -4.0, 32.0, 14.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(38, 190)
          ..relativeQuadraticBezierTo(cx, cy, dx, dy),
        frond,
      );
    }
  }

  void _citadel(Canvas canvas) {
    const navy = AppColors.nileNavy;
    const tint = AppColors.borderStrong;
    canvas.drawRect(const Rect.fromLTWH(0, 0, _w, _h), _fill(AppColors.skyTint));
    canvas.drawCircle(const Offset(224, 118), 42, _fill(AppColors.sunGold));
    canvas.drawRect(const Rect.fromLTWH(0, 300, _w, 100), _fill(AppColors.lapisBlue));
    final wave = Paint()
      ..color = AppColors.skyTint.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final (x, y) in const [(20.0, 330.0), (170.0, 350.0), (60.0, 376.0)]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + 15, y - 8, x + 30, y)
          ..quadraticBezierTo(x + 45, y + 8, x + 60, y),
        wave,
      );
    }
    void rect(double x, double y, double w, double h, Color c) => canvas.drawRect(Rect.fromLTWH(x, y, w, h), _fill(c));
    rect(96, 172, 108, 130, AppColors.white);
    rect(172, 172, 32, 130, tint);
    rect(66, 212, 34, 90, AppColors.white);
    rect(200, 212, 34, 90, tint);
    for (var i = 0; i < 5; i++) {
      rect(96 + 16.0 * i, 162, 10, 10, AppColors.white);
    }
    rect(176, 162, 10, 10, tint);
    rect(192, 162, 10, 10, tint);
    for (final x in const [66.0, 78.0, 90.0]) {
      rect(x, 202, 8, 10, AppColors.white);
    }
    for (final x in const [200.0, 212.0, 224.0]) {
      rect(x, 202, 8, 10, tint);
    }
    canvas.drawPath(
      Path()
        ..moveTo(138, 302)
        ..lineTo(138, 262)
        ..quadraticBezierTo(150, 244, 162, 262)
        ..lineTo(162, 302)
        ..close(),
      _fill(navy),
    );
    for (final (x, y) in const [(118.0, 198.0), (174.0, 198.0), (140.0, 204.0)]) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, 8, 18), const Radius.circular(4)), _fill(navy));
    }
    rect(22, 230, 9, 72, navy);
    rect(18, 226, 17, 6, navy);
  }

  @override
  bool shouldRepaint(covariant _PosterArtPainter oldDelegate) => oldDelegate.style != style;
}
