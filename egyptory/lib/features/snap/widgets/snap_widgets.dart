import 'package:flutter/material.dart';

import '../../../core/models/models.dart';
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

/// The wireframe's poster art behind Snap before a photo: pyramids for
/// Cairo and Giza, temple columns elsewhere.
PosterArtStyle snapArtFor(Place? place) => switch (place?.cityId) {
  'cairo' || 'giza' => PosterArtStyle.pyramids,
  _ => PosterArtStyle.temple,
};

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
