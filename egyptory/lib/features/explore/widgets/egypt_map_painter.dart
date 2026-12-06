import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/city_status.dart';
import '../data/egypt_paths.dart';
import '../data/map_destinations.dart';
import 'egypt_map_geometry.dart';

/// Colours that exist only on the Egypt map (docs/MAP_SPEC.md). Everything else
/// comes from [AppColors].
abstract final class MapColors {
  static const sea = Color(0xFFDCE8FB);
  static const land = Color(0xFFFFF3C4);
  static const comingSoonRing = Color(0xFFC98A00);
  static const comingSoonLabel = Color(0xFF8A6A1F);
  static const seaLabel = Color(0xFF7C93BE);
}

// The Nile and its two delta branches, on the same artboard as the paths.
const _nile = [241.2, 261.2, 240.3, 232.7, 234.3, 210.6, 236.2, 196.4, 208.3, 184.4, 194.1, 165.1, 182.3, 136.8, 191.9, 107.0, 195.5, 78.5];
const _deltaWest = [195.5, 78.5, 189.2, 60.0, 174.1, 33.9];
const _deltaEast = [195.5, 78.5, 200.1, 57.0, 211.1, 34.9];

/// Draws the map on the 366 x 352 artboard, scaled to the widget size.
///
/// [transform] is the InteractiveViewer matrix. The painter only reads its
/// scale, so strokes, pins and labels grow more slowly than the land when
/// zoomed (they stay readable and do not become huge), and the names of other
/// governorates appear once the map is zoomed in (scale > 2).
class EgyptMapPainter extends CustomPainter {
  EgyptMapPainter({
    required this.statuses,
    required this.markers,
    required this.names,
    required this.transform,
    required this.seaMediterranean,
    required this.seaRed,
  }) : super(repaint: transform);

  final Map<String, CityStatus> statuses;
  final List<MapMarker> markers;

  /// cityId -> display name for the zoomed-in governorate labels.
  final Map<String, String> names;
  final TransformationController transform;
  final String seaMediterranean;
  final String seaRed;

  static const _nameZoom = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final f = size.width / egyptMapWidth;
    final zoom = transform.value.getMaxScaleOnAxis();
    // Counter-scale for strokes, pins and labels.
    final k = zoom <= 1 ? 1.0 : math.pow(zoom, -0.65).toDouble();

    canvas.save();
    canvas.scale(f);
    canvas.drawRect(const Rect.fromLTWH(0, 0, egyptMapWidth, egyptMapHeight), Paint()..color = MapColors.sea);

    final paths = EgyptMapGeometry.paths;
    final white = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4 * k
      ..strokeJoin = StrokeJoin.round
      ..color = AppColors.white;
    for (final e in paths.entries) {
      final explored = statuses[e.key] == CityStatus.explored;
      canvas.drawPath(e.value, Paint()..color = explored ? AppColors.sunGold : MapColors.land);
      canvas.drawPath(e.value, white);
    }
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1 * k
      ..strokeJoin = StrokeJoin.round
      ..color = AppColors.nileNavy.withValues(alpha: 0.85);
    for (final e in paths.entries) {
      if (statuses[e.key] == CityStatus.explored) canvas.drawPath(e.value, outline);
    }

    _polyline(canvas, _nile, 3 * k);
    _polyline(canvas, _deltaWest, 2 * k);
    _polyline(canvas, _deltaEast, 2 * k);

    _seaLabel(canvas, seaMediterranean, const Offset(83, 11), 0, k);
    _seaLabel(canvas, seaRed, const Offset(311, 244), 52 * math.pi / 180, k, pivot: const Offset(315, 244));

    if (zoom > _nameZoom) _governorateNames(canvas, k);

    // Muted destinations first, bold city pins on top (as in the wireframe).
    for (final m in markers.where((m) => m.status == CityStatus.comingSoon)) {
      _pin(canvas, m, k);
    }
    for (final m in markers.where((m) => m.status != CityStatus.comingSoon)) {
      _pin(canvas, m, k);
    }
    canvas.restore();
  }

  void _polyline(Canvas canvas, List<double> pts, double width) {
    final p = Path()..moveTo(pts[0], pts[1]);
    for (var i = 2; i < pts.length; i += 2) {
      p.lineTo(pts[i], pts[i + 1]);
    }
    canvas.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = AppColors.lapisBlue,
    );
  }

  void _seaLabel(Canvas canvas, String text, Offset at, double angle, double k, {Offset? pivot}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: AppTextStyles.body('en', size: 10, weight: FontWeight.w700, color: MapColors.seaLabel)
            .copyWith(fontStyle: FontStyle.italic, letterSpacing: 0.6),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final baseline = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    canvas.save();
    if (angle != 0) {
      canvas.translate(pivot!.dx, pivot.dy);
      canvas.rotate(angle);
      canvas.translate(-pivot.dx, -pivot.dy);
    }
    tp.paint(canvas, Offset(at.dx, at.dy - baseline));
    canvas.restore();
  }

  void _governorateNames(Canvas canvas, double k) {
    final labelled = {for (final m in markers) m.cityId};
    for (final g in egyptGovernorates) {
      if (labelled.contains(g.cityId)) continue;
      final name = names[g.cityId] ?? g.nameEn;
      final at = EgyptMapGeometry.boundsOf(g.cityId).center;
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.scale(k);
      _label(
        canvas,
        name,
        Offset.zero,
        const MapLabelSpot(0, 0, TextAlign.center),
        size: 10.5,
        weight: FontWeight.w700,
        color: MapColors.comingSoonLabel,
        halo: MapColors.land,
        haloWidth: 3,
        centered: true,
      );
      canvas.restore();
    }
  }

  void _pin(Canvas canvas, MapMarker m, double k) {
    canvas.save();
    canvas.translate(m.position.dx, m.position.dy);
    canvas.scale(k);
    switch (m.status) {
      case CityStatus.explored:
        canvas.drawCircle(Offset.zero, 8, Paint()..color = AppColors.sunGold);
        canvas.drawCircle(
          Offset.zero,
          8,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..color = AppColors.nileNavy,
        );
        canvas.drawCircle(Offset.zero, 2.6, Paint()..color = AppColors.nileNavy);
      case CityStatus.available:
        canvas.drawCircle(Offset.zero, 4.5, Paint()..color = AppColors.white);
        canvas.drawCircle(
          Offset.zero,
          4.5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = AppColors.nileNavy,
        );
      case CityStatus.comingSoon:
        canvas.drawCircle(Offset.zero, 4, Paint()..color = MapColors.land);
        canvas.drawCircle(
          Offset.zero,
          4,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = MapColors.comingSoonRing,
        );
    }
    final muted = m.status == CityStatus.comingSoon;
    _label(
      canvas,
      m.label,
      Offset.zero,
      m.spot,
      size: muted ? 10.5 : 12,
      weight: muted ? FontWeight.w700 : FontWeight.w800,
      color: muted ? MapColors.comingSoonLabel : AppColors.nileNavy,
      halo: muted ? MapColors.land : AppColors.white,
      haloWidth: muted ? 3 : 3.2,
    );
    canvas.restore();
  }

  /// Text with a halo, anchored like SVG `text-anchor` at (origin + spot).
  void _label(
    Canvas canvas,
    String text,
    Offset origin,
    MapLabelSpot spot, {
    required double size,
    required FontWeight weight,
    required Color color,
    required Color halo,
    required double haloWidth,
    bool centered = false,
  }) {
    final base = AppTextStyles.body('en', size: size, weight: weight, color: color);
    final haloStyle = TextStyle(
      inherit: false,
      fontFamily: base.fontFamily,
      fontFamilyFallback: base.fontFamilyFallback,
      fontSize: size,
      fontWeight: weight,
      foreground: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = haloWidth
        ..strokeJoin = StrokeJoin.round
        ..color = halo,
    );
    TextPainter make(TextStyle s) => TextPainter(text: TextSpan(text: text, style: s), textDirection: TextDirection.ltr)..layout();
    final fill = make(base);
    final stroke = make(haloStyle);
    final baseline = fill.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    final x = origin.dx + spot.dx;
    final y = centered ? origin.dy - fill.height / 2 : origin.dy + spot.dy - baseline;
    final left = switch (spot.align) {
      TextAlign.center || TextAlign.justify => x - fill.width / 2,
      TextAlign.end || TextAlign.right => x - fill.width,
      _ => x,
    };
    stroke.paint(canvas, Offset(left, y));
    fill.paint(canvas, Offset(left, y));
  }

  @override
  bool shouldRepaint(EgyptMapPainter old) =>
      old.statuses != statuses || old.markers != markers || old.names != names || old.seaRed != seaRed || old.seaMediterranean != seaMediterranean;
}
