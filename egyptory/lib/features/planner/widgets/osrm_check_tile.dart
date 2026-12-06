import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/services/location_service.dart';
import '../../../core/services/osrm_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';

/// What OSRM said about one pair of places, next to our own estimates.
class OsrmCheckResult {
  const OsrmCheckResult({
    required this.osrmMinutes,
    required this.roadMeters,
    required this.straightMeters,
  });

  /// `walkingMatrix` duration (what the server calls "foot").
  final int osrmMinutes;

  /// `roadDistanceMatrix` distance.
  final int roadMeters;

  /// Great-circle distance.
  final int straightMeters;

  int get walkFromRoadMinutes => OsrmService.walkMinutesFromMeters(roadMeters);
  int get walkFromStraightMinutes => OsrmService.walkMinutesFromMeters(straightMeters);

  /// True when the server's duration is about a walking duration for the road
  /// distance. Driving durations come out around a tenth of it.
  bool get durationLooksLikeWalking => osrmMinutes * 2 >= walkFromRoadMinutes;
}

/// DEBUG tool. Calls the OSRM walking matrix and the road-distance matrix for
/// two known Luxor places and prints them next to the straight-line estimate
/// at 83 m/min, so we can see whether the public server honours `foot`.
///
/// Add it to the developer screen (`/dev`) with `const OsrmCheckTile()`.
class OsrmCheckTile extends StatefulWidget {
  const OsrmCheckTile({super.key});

  @override
  State<OsrmCheckTile> createState() => _OsrmCheckTileState();
}

class _OsrmCheckTileState extends State<OsrmCheckTile> {
  static const _from = LocationPresets.karnak;
  static const _to = LocationPresets.luxorTemple;

  bool _busy = false;
  String? _report;

  Future<void> _run() async {
    final osrm = context.read<OsrmService>();
    setState(() {
      _busy = true;
      _report = null;
    });
    String report;
    try {
      final points = [_from.position, _to.position];
      final minutes = await osrm.walkingMatrix(points);
      final meters = await osrm.roadDistanceMatrix(points);
      final straight = Geo.meters(_from.position, _to.position).round();
      final forward = OsrmCheckResult(osrmMinutes: minutes[0][1], roadMeters: meters[0][1], straightMeters: straight);
      final back = OsrmCheckResult(osrmMinutes: minutes[1][0], roadMeters: meters[1][0], straightMeters: straight);
      report = '${_from.label} → ${_to.label}\n${_line(forward)}\n\n'
          '${_to.label} → ${_from.label}\n${_line(back)}\n\n'
          '${forward.durationLooksLikeWalking ? 'Durations look like walking: the foot profile is honoured.' : 'Durations are NOT walking-like: the foot profile is ignored. Use roadDistanceMatrix / ${OsrmService.walkMetersPerMinute} m per min.'}\n'
          '(If every figure equals the straight-line estimate, the server was unreachable and the fallback answered.)';
    } catch (e) {
      report = 'Check failed: $e';
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _report = report;
    });
  }

  static String _line(OsrmCheckResult r) => 'OSRM foot duration: ${r.osrmMinutes} min\n'
      'OSRM road distance: ${r.roadMeters} m → ${r.walkFromRoadMinutes} min at ${OsrmService.walkMetersPerMinute} m/min\n'
      'Straight line: ${r.straightMeters} m → ${r.walkFromStraightMinutes} min at ${OsrmService.walkMetersPerMinute} m/min';

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('OSRM walking check'),
          AppButton('Check Karnak → Luxor Temple', onPressed: _busy ? null : _run, loading: _busy),
          if (_report != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: SelectableText(_report!, style: Theme.of(context).textTheme.bodySmall),
            ),
        ],
      );
}
