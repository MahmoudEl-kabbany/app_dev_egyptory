import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/city_status.dart';
import '../../explore/data/poster_looks.dart';
import '../../explore/widgets/egypt_map.dart';

/// "7 of 27": the count big and navy, "of 27" small and muted (Passport.png).
class PassportCount extends StatelessWidget {
  const PassportCount({super.key, required this.count, required this.total});

  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return Semantics(
      label: context.l10n.passport_progress(count),
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$count',
              style: AppTextStyles.body(lang, size: 28, weight: FontWeight.w800, color: AppColors.nileNavy),
            ),
            TextSpan(
              text: ' of $total',
              style: AppTextStyles.body(lang, size: 15, weight: FontWeight.w700, color: AppColors.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// The illustrated Egypt map in a rounded card, explored cities gold and
/// labelled, with the "Gold = explored" chip in the corner.
class PassportMapCard extends StatelessWidget {
  const PassportMapCard({
    super.key,
    required this.cities,
    required this.statuses,
    this.mapKey,
    this.onSelected,
  });

  final List<City> cities;
  final Map<String, CityStatus> statuses;
  final GlobalKey<EgyptMapState>? mapKey;
  final void Function(String cityId)? onSelected;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      EgyptMap(key: mapKey, cities: cities, statuses: statuses, onSelected: onSelected ?? (_) {}),
      // Bottom-end corner: the top one would cover the Alexandria label and
      // the bottom-start one sits under the stamp.
      PositionedDirectional(
        bottom: 14,
        end: 14,
        child: IgnorePointer(child: Pill(context.l10n.explore_passportGold)),
      ),
    ],
  );
}

/// The latest stamp: a tilted postcard with a perforated edge, the city's own
/// art, its name in English and Arabic and "VISITED 14 NOV".
class StampCard extends StatelessWidget {
  const StampCard({super.key, required this.cityId, required this.name, required this.nameAr, this.visited});

  final String cityId;
  final String name;
  final String nameAr;
  final DateTime? visited;

  static const width = 170.0;
  static const height = 214.0;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final date = visited == null ? null : DateFormat('d MMM', 'en').format(visited!).toUpperCase();
    return Semantics(
      label: name,
      child: Transform.rotate(
        angle: -0.1,
        child: SizedBox(
          width: width,
          height: height,
          child: CustomPaint(
            painter: _StampPainter(),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: posterLookFor(cityId).scene(),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: PosterTitle(name, size: 26, color: AppColors.nileNavy, maxLines: 1),
                      ),
                      if (nameAr.isNotEmpty)
                        Flexible(
                          child: ArabicText(nameAr, display: true, size: 16, maxLines: 1, color: AppColors.nileNavy),
                        ),
                    ],
                  ),
                  if (date != null)
                    Text(
                      context.l10n.explore_passportVisited(date).toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body(
                        lang,
                        size: 11,
                        weight: FontWeight.w800,
                        color: AppColors.inkMuted,
                      ).copyWith(letterSpacing: 0.4),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Navy postage-stamp frame: a navy plate with round perforation holes along
/// its edge and a white face inset inside it.
class _StampPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final plate = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(6));
    // The shadow goes under everything, or it would darken the face.
    canvas.drawShadow(Path()..addRRect(plate), AppColors.nileNavy, 5, true);
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRRect(plate, Paint()..color = AppColors.nileNavy);
    // Perforation: holes cut out along the four edges.
    const r = 3.4;
    const step = 11.0;
    final hole = Paint()..blendMode = BlendMode.clear;
    for (var x = step / 2; x < size.width; x += step) {
      canvas.drawCircle(Offset(x, 0), r, hole);
      canvas.drawCircle(Offset(x, size.height), r, hole);
    }
    for (var y = step / 2; y < size.height; y += step) {
      canvas.drawCircle(Offset(0, y), r, hole);
      canvas.drawCircle(Offset(size.width, y), r, hole);
    }
    canvas.restore();
    final face = RRect.fromRectAndRadius(Rect.fromLTWH(7, 7, size.width - 14, size.height - 14), const Radius.circular(3));
    canvas.drawRRect(face, Paint()..color = AppColors.white);
  }

  @override
  bool shouldRepaint(_StampPainter oldDelegate) => false;
}

/// A small visited-city tile in the album strip: the city's art, rounded.
class PassportThumb extends StatelessWidget {
  const PassportThumb({super.key, required this.cityId, required this.name, required this.onTap});

  static const width = 62.0;
  static const height = 76.0;

  final String cityId;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: name,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        height: height,
        child: ClipRRect(borderRadius: BorderRadius.circular(AppRadius.input - 4), child: posterLookFor(cityId).scene()),
      ),
    ),
  );
}

/// A dashed "Locked" tile for a city that has no stamp yet.
class LockedThumb extends StatelessWidget {
  const LockedThumb({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 76,
    height: PassportThumb.height,
    child: CustomPaint(
      painter: _DashedPainter(),
      child: Center(
        child: Text(
          context.l10n.passport_locked,
          style: AppTextStyles.body(context.lang, size: 12, weight: FontWeight.w700, color: AppColors.hint),
        ),
      ),
    ),
  );
}

class _DashedPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)));
    final paint = Paint()
      ..color = AppColors.borderStrong
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, math.min(d + 6, metric.length)), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPainter oldDelegate) => false;
}
