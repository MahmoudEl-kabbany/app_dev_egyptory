import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';

/// OWNER: Rana Ali. Drawing helpers for the flat scenes. Shapes are placed in
/// units of [u] from the bottom centre of the box, x to the right and y UP, so
/// a scene scales to any box: a 64px circle, a 350x130 card, a 120x170 poster.
/// Bands ([band]) always span the full width, so wide boxes are filled too.
///
/// What is visible: about +-0.4u on a tall poster, +-0.5u in a circle,
/// +-1.35u on a hub card. The subject stays inside +-0.4u.
class SceneKit {
  SceneKit(this.canvas, this.r) : u = math.min(r.height, r.width * 1.25);

  final Canvas canvas;
  final Rect r;
  final double u;

  Offset p(double x, double y) => Offset(r.center.dx + x * u, r.bottom - y * u);

  Rect box(double x0, double y0, double x1, double y1) => Rect.fromPoints(p(x0, y0), p(x1, y1));

  /// A band across the whole width between heights [y0] and [y1].
  Rect band(double y0, double y1) => Rect.fromLTRB(r.left, r.bottom - y1 * u, r.right, r.bottom - y0 * u);

  static Paint fill(Color c) => Paint()
    ..color = c
    ..isAntiAlias = true;

  void sky(Color c) => canvas.drawRect(r, fill(c));

  void rect(Rect rect, Color c) => canvas.drawRect(rect, fill(c));

  void block(double x0, double y0, double x1, double y1, Color c) => rect(box(x0, y0, x1, y1), c);

  void ground(double y0, double y1, Color c) => rect(band(y0, y1), c);

  void circle(double x, double y, double radius, Color c) => canvas.drawCircle(p(x, y), radius * u, fill(c));

  void oval(double x, double y, double w, double h, Color c) =>
      canvas.drawOval(Rect.fromCenter(center: p(x, y), width: w * u, height: h * u), fill(c));

  void poly(List<(double, double)> pts, Color c) => canvas.drawPath(path(pts), fill(c));

  Path path(List<(double, double)> pts) {
    final first = p(pts.first.$1, pts.first.$2);
    final out = Path()..moveTo(first.dx, first.dy);
    for (final (x, y) in pts.skip(1)) {
      final o = p(x, y);
      out.lineTo(o.dx, o.dy);
    }
    return out..close();
  }

  /// A round-topped opening: a rectangle from [y0] to [y1] under a half circle.
  void arch(double x, double halfWidth, double y0, double y1, Color c) {
    block(x - halfWidth, y0, x + halfWidth, y1, c);
    circle(x, y1, halfWidth, c);
  }

  /// A pointed (keel) arch, the Islamic Cairo shape.
  void keelArch(double x, double halfWidth, double y0, double y1, Color c) {
    block(x - halfWidth, y0, x + halfWidth, y1, c);
    poly([(x - halfWidth, y1), (x - halfWidth * 0.75, y1 + halfWidth * 0.8), (x, y1 + halfWidth * 1.5), (x + halfWidth * 0.75, y1 + halfWidth * 0.8), (x + halfWidth, y1)], c);
  }

  /// A stroked polyline (rails, ripples, palm trunks).
  void line(List<(double, double)> pts, double width, Color c) {
    final first = p(pts.first.$1, pts.first.$2);
    final out = Path()..moveTo(first.dx, first.dy);
    for (final (x, y) in pts.skip(1)) {
      final o = p(x, y);
      out.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(
      out,
      Paint()
        ..color = c
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(width * u, 0.8)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true,
    );
  }

  /// A curved stroke from [a] through the control point [c] to [b].
  void curve((double, double) a, (double, double) c, (double, double) b, double width, Color color) {
    final pa = p(a.$1, a.$2), pc = p(c.$1, c.$2), pb = p(b.$1, b.$2);
    canvas.drawPath(
      Path()
        ..moveTo(pa.dx, pa.dy)
        ..quadraticBezierTo(pc.dx, pc.dy, pb.dx, pb.dy),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(width * u, 0.8)
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true,
    );
  }

  /// A palm: a curved trunk from ([x], [y]) up to [height], fronds at the top.
  void palm(double x, double y, double height, Color c, {double lean = 0.06}) {
    final top = (x + lean, y + height);
    curve((x, y), (x - lean * 0.5, y + height * 0.55), top, 0.035 * (height / 0.5), c);
    for (final (dx, dy) in const [(-0.2, -0.07), (-0.15, 0.06), (0.0, 0.1), (0.15, 0.05), (0.2, -0.08)]) {
      final s = height / 0.5;
      final tip = (top.$1 + dx * s, top.$2 + dy * s);
      final ctl = (top.$1 + dx * s * 0.5, top.$2 + (dy + 0.07) * s);
      final pt = p(top.$1, top.$2), pc = p(ctl.$1, ctl.$2), pe = p(tip.$1, tip.$2);
      final pc2 = p(ctl.$1, ctl.$2 - 0.05 * s);
      canvas.drawPath(
        Path()
          ..moveTo(pt.dx, pt.dy)
          ..quadraticBezierTo(pc.dx, pc.dy, pe.dx, pe.dy)
          ..quadraticBezierTo(pc2.dx, pc2.dy, pt.dx, pt.dy),
        fill(c),
      );
    }
  }

  /// Fixed star positions in the top [fraction] of the box (never flicker).
  void stars({double fraction = 0.5, double alpha = 0.85}) {
    final area = Rect.fromLTRB(r.left, r.top, r.right, r.top + r.height * fraction);
    final radius = (u * 0.008).clamp(0.7, 1.8);
    final paint = fill(AppColors.white.withValues(alpha: alpha));
    for (final (fx, fy) in starSpots) {
      canvas.drawCircle(Offset(area.left + fx * area.width, area.top + fy * area.height), radius, paint);
    }
  }

  /// Water ripples: short pale strokes at the given points.
  void ripples(List<(double, double)> at, Color c, {double length = 0.12}) {
    for (final (x, y) in at) {
      line([(x, y), (x + length, y)], 0.012, c);
    }
  }
}

/// Star positions as fractions of the sky area.
const List<(double, double)> starSpots = [
  (0.08, 0.12), (0.22, 0.30), (0.35, 0.08), (0.48, 0.22), (0.62, 0.10), (0.74, 0.34),
  (0.88, 0.16), (0.14, 0.52), (0.42, 0.46), (0.68, 0.56), (0.94, 0.48), (0.30, 0.66),
  (0.56, 0.72), (0.82, 0.70), (0.05, 0.80),
];
