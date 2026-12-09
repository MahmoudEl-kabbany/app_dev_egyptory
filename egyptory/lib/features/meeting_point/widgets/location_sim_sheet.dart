import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../core/config/app_config.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';

/// Demo-location controls (proposal 5D): switch between real GPS and a
/// simulated position, teleport to a preset, or walk to a point. Used by the
/// [LocationChip] sheet and the debug Developer tools screen.
class LocationSimControls extends StatelessWidget {
  const LocationSimControls({super.key, this.walkTarget});

  /// Shown as "Walk to the meeting point" when given.
  final LatLng? walkTarget;

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocationService>();
    final l10n = context.l10n;
    Widget presets(String title, List<LocationPreset> list) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xs),
              child: Text(title, style: Theme.of(context).textTheme.labelLarge),
            ),
            Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.xs, children: [
              for (final p in list)
                ActionChip(
                  avatar: const Icon(Icons.place_outlined, size: 18),
                  label: Text(p.label),
                  onPressed: () => loc.teleport(p.position),
                ),
            ]),
          ],
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.loc_useSimulated),
          subtitle: Text(loc.isSimulated
              ? '${loc.simulatedPosition.latitude.toStringAsFixed(5)}, ${loc.simulatedPosition.longitude.toStringAsFixed(5)}'
              : l10n.loc_realGps),
          value: loc.isSimulated,
          onChanged: loc.setSimulated,
        ),
        if (loc.isSimulated) ...[
          if (walkTarget != null)
            FilledButton.tonalIcon(
              onPressed: () => loc.walkTo(walkTarget!),
              icon: const Icon(Icons.directions_walk),
              label: Text(l10n.loc_walkToMeet),
            ),
          presets(l10n.loc_luxor, LocationPresets.luxor),
          presets(l10n.loc_cairo, LocationPresets.cairo),
        ],
      ],
    );
  }
}

Future<void> showLocationSimSheet(BuildContext context, {LatLng? walkTarget}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PosterTitle(ctx.l10n.loc_title, size: 26),
              LocationSimControls(walkTarget: walkTarget),
            ],
          ),
        ),
      ),
    );

/// App-bar chip: "Simulated · Karnak Temple entrance" or "GPS". Tapping it
/// opens the demo-location sheet. Hidden in release builds unless the app
/// was started with DEMO_LOCATION=true, so real users never see it.
class LocationChip extends StatelessWidget {
  const LocationChip({super.key, this.walkTarget, this.compact = false});
  final LatLng? walkTarget;

  /// Icon only (for crowded app bars).
  final bool compact;

  static bool get enabled => AppConfig.demoLocation || kDebugMode;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();
    final loc = context.watch<LocationService>();
    final l10n = context.l10n;
    final label = loc.isSimulated
        ? l10n.loc_simulated(LocationPresets.near(loc.simulatedPosition)?.label ??
            '${loc.simulatedPosition.latitude.toStringAsFixed(3)}, ${loc.simulatedPosition.longitude.toStringAsFixed(3)}')
        : l10n.loc_gps;
    final icon = loc.isSimulated ? Icons.location_searching : Icons.gps_fixed;
    void open() => showLocationSimSheet(context, walkTarget: walkTarget);
    if (compact) return IconButton(tooltip: label, onPressed: open, icon: Icon(icon));
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
      child: ActionChip(
        avatar: Icon(icon, size: 16, color: AppColors.nileNavy),
        label: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 160),
          child: Text(label, overflow: TextOverflow.ellipsis),
        ),
        onPressed: open,
      ),
    );
  }
}
