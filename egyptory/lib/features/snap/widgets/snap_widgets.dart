import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';

/// "120 m" below a kilometre, then "1.4 km" (and "12 km" from 10 km).
String formatDistance(AppLocalizations l10n, double meters) {
  if (meters < 1000) return l10n.snap_meters(meters.round());
  final km = meters / 1000;
  return l10n.snap_km(km < 10 ? km.toStringAsFixed(1) : km.round().toString());
}

/// "m:ss".
String formatClock(int seconds) => '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// Rough speaking time of [text] at the narration speech rate, in seconds.
int estimateSpeechSeconds(String text, String lang) {
  final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  final perSecond = lang == 'ar' ? 2.0 : 2.5;
  return words == 0 ? 0 : (words / perSecond).ceil().clamp(1, 600);
}

/// Behind Snap before a photo: one skyline for all of Egypt (pyramids, an
/// obelisk, temple columns, a mosque dome and minaret) under the gold sun,
/// in the wireframe's poster colours. Fills its parent and crops like the
/// wireframe art (`preserveAspectRatio="slice"`).
class EgyptSkylineArt extends StatelessWidget {
  const EgyptSkylineArt({super.key});

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: CustomPaint(painter: _SkylinePainter(), size: Size.infinite),
  );
}

class _SkylinePainter extends CustomPainter {
  const _SkylinePainter();

  // Artboard, as in the wireframe SVGs.
  static const _w = 300.0;
  static const _h = 400.0;

  /// The skyline stands on this line; the navy ground is below it.
  static const _ground = 322.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final s = math.max(size.width / _w, size.height / _h);
    canvas.translate((size.width - _w * s) / 2, (size.height - _h * s) / 2);
    canvas.scale(s);

    Paint fill(Color c) => Paint()..color = c;
    final light = fill(AppColors.goldMid);
    final shade = fill(AppColors.deepGold);
    final lines = Paint()
      ..color = AppColors.nileNavy.withValues(alpha: 0.35)
      ..strokeWidth = 1.5;

    canvas.drawRect(const Rect.fromLTWH(0, 0, _w, _h), fill(AppColors.lapisBlue));
    canvas.drawCircle(const Offset(150, 118), 62, fill(AppColors.sunGold));

    // Pyramids: a small light one behind, a big one with a shaded face.
    canvas.drawPath(Path()..moveTo(78, _ground)..lineTo(116, 256)..lineTo(154, _ground)..close(), light);
    canvas.drawPath(Path()..moveTo(-6, _ground)..lineTo(56, 214)..lineTo(66, _ground)..close(), light);
    canvas.drawPath(Path()..moveTo(56, 214)..lineTo(118, _ground)..lineTo(66, _ground)..close(), shade);

    // Obelisk with its pyramidion, below the sun.
    canvas.drawPath(Path()..moveTo(130, _ground)..lineTo(133, 204)..lineTo(145, 204)..lineTo(148, _ground)..close(), shade);
    canvas.drawPath(Path()..moveTo(133, 204)..lineTo(139, 192)..lineTo(145, 204)..close(), fill(AppColors.sunGold));
    canvas.drawLine(const Offset(139, 212), const Offset(139, 316), lines);

    // Temple: lintel on two fluted columns with capitals.
    canvas.drawRect(const Rect.fromLTWH(154, 232, 70, 12), shade);
    canvas.drawRect(const Rect.fromLTWH(154, 232, 70, 4), fill(AppColors.sunGold));
    for (final x in [161.0, 197.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(x - 4, 256)
          ..cubicTo(x - 4, 248, x + 2, 244, x + 10, 244)
          ..cubicTo(x + 18, 244, x + 24, 248, x + 24, 256)
          ..close(),
        shade,
      );
      canvas.drawRect(Rect.fromLTWH(x, 256, 20, _ground - 256 - 4), light);
      for (final dx in [5.0, 10.0, 15.0]) {
        canvas.drawLine(Offset(x + dx, 256), Offset(x + dx, _ground - 4), lines);
      }
      canvas.drawRect(Rect.fromLTWH(x - 3, _ground - 5, 26, 5), shade);
    }

    // Mosque: dome on a base, and a minaret.
    canvas.drawRect(const Rect.fromLTWH(230, 284, 44, _ground - 284), light);
    canvas.drawArc(const Rect.fromLTWH(232, 256, 40, 56), math.pi, math.pi, true, shade);
    canvas.drawRect(const Rect.fromLTWH(251, 248, 2, 10), shade);
    canvas.drawRect(const Rect.fromLTWH(242, 296, 8, 14), lines);
    canvas.drawRect(const Rect.fromLTWH(256, 296, 8, 14), lines);
    canvas.drawRect(const Rect.fromLTWH(279, 214, 10, _ground - 214), light);
    canvas.drawRect(const Rect.fromLTWH(276, 240, 16, 4), shade);
    canvas.drawRect(const Rect.fromLTWH(276, 272, 16, 4), shade);
    canvas.drawPath(Path()..moveTo(278, 214)..lineTo(284, 196)..lineTo(290, 214)..close(), shade);

    // Navy ground with the Nile running through it.
    canvas.drawRect(const Rect.fromLTWH(0, _ground, _w, _h - _ground), fill(AppColors.nileNavy));
    canvas.drawPath(
      Path()
        ..moveTo(0, 350)
        ..cubicTo(60, 340, 110, 362, 170, 352)
        ..cubicTo(220, 344, 260, 358, 300, 350)
        ..lineTo(300, 358)
        ..cubicTo(260, 366, 220, 352, 170, 360)
        ..cubicTo(110, 370, 60, 348, 0, 358)
        ..close(),
      fill(AppColors.midNavy),
    );
  }

  @override
  bool shouldRepaint(_SkylinePainter old) => false;
}

/// The four gold viewfinder corners over the photo (30x30, 4px, Fig. 5).
class ViewfinderCorners extends StatelessWidget {
  const ViewfinderCorners({super.key});

  static const double _size = 30;
  static const double _stroke = 4;
  static const double _inset = 46;
  static const double _top = 150;
  static const double _bottom = 290;

  @override
  Widget build(BuildContext context) {
    const side = BorderSide(color: AppColors.sunGold, width: _stroke);
    Widget corner(Border border) => Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(border: border),
    );
    return IgnorePointer(
      child: Stack(
        children: [
          PositionedDirectional(
            start: _inset,
            top: _top,
            child: corner(const Border(left: side, top: side)),
          ),
          PositionedDirectional(
            end: _inset,
            top: _top,
            child: corner(const Border(right: side, top: side)),
          ),
          PositionedDirectional(
            start: _inset,
            top: _bottom,
            child: corner(const Border(left: side, bottom: side)),
          ),
          PositionedDirectional(
            end: _inset,
            top: _bottom,
            child: corner(const Border(right: side, bottom: side)),
          ),
        ],
      ),
    );
  }
}

/// Waveform bars: gold up to [progress], pale after it; they pulse while
/// [playing].
class NarrationWaveform extends StatefulWidget {
  const NarrationWaveform({super.key, required this.progress, required this.playing});

  /// 0..1.
  final double progress;
  final bool playing;

  /// Bar heights from the wireframe.
  static const heights = <double>[10, 18, 26, 14, 30, 22, 12, 28, 20, 34, 16, 24, 10, 30, 18, 12, 26, 20, 14, 22, 10, 18];

  @override
  State<NarrationWaveform> createState() => _NarrationWaveformState();
}

class _NarrationWaveformState extends State<NarrationWaveform> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void initState() {
    super.initState();
    if (widget.playing) _pulse.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(NarrationWaveform old) {
    super.didUpdateWidget(old);
    if (widget.playing && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!widget.playing && _pulse.isAnimating) {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: LayoutBuilder(
        // As many bars as fit (5 wide, 3 apart), at most the wireframe's 22.
        builder: (context, box) {
          final count = ((box.maxWidth + 3) ~/ 8).clamp(0, NarrationWaveform.heights.length);
          final bars = NarrationWaveform.heights.sublist(0, count);
          final played = (widget.progress.clamp(0.0, 1.0) * bars.length).round();
          return AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) => ClipRect(
              child: Row(
                children: [
                  for (var i = 0; i < bars.length; i++) ...[
                    if (i > 0) const SizedBox(width: 3),
                    Container(
                      key: ValueKey('wave$i'),
                      width: 5,
                      // Alternate bars move in opposite directions while playing.
                      height: bars[i] * (1 + (widget.playing ? (i.isEven ? 0.25 : -0.25) * _pulse.value : 0)),
                      decoration: BoxDecoration(
                        color: i < played ? AppColors.sunGold : AppColors.borderStrong,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Gold play circle, waveform and "0:12 / 0:30" (Fig. 5).
class NarrationPlayerRow extends StatelessWidget {
  const NarrationPlayerRow({super.key, required this.playing, required this.elapsed, required this.total, this.onToggle});

  final bool playing;
  final int elapsed;
  final int total;

  /// Null disables the button (no narration yet).
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Semantics(
          button: true,
          enabled: onToggle != null,
          label: playing ? l10n.snap_stop : l10n.snap_play,
          excludeSemantics: true,
          child: Material(
            key: const ValueKey('snapPlay'),
            color: onToggle == null ? AppColors.goldLight : AppColors.sunGold,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onToggle,
              child: SizedBox(
                width: 56,
                height: 56,
                child: Icon(playing ? Icons.stop_rounded : Icons.play_arrow_rounded, size: 34, color: AppColors.nileNavy),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: NarrationWaveform(progress: total == 0 ? 0 : elapsed / total, playing: playing),
        ),
        const SizedBox(width: 12),
        Text(
          '${formatClock(elapsed)} / ${formatClock(total)}',
          key: const ValueKey('snapClock'),
          style: AppTextStyles.body(context.lang, size: 12, weight: FontWeight.w700, color: AppColors.nileNavy),
        ),
      ],
    );
  }
}
