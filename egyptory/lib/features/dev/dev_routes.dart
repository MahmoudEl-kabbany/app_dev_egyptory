import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/state/session_state.dart';
import '../../core/state/settings_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import '../meeting_point/widgets/location_sim_sheet.dart';

/// SHARED (debug builds only). Developer tools: location simulator for the
/// two-emulator demo, session info, language switch, and an index of every
/// route so you can jump straight to the screen you're building.
/// Open it from Settings → Developer tools, or `context.push(AppRoutes.dev)`.
final List<RouteBase> devRoutes = [
  GoRoute(path: AppRoutes.dev, builder: (_, _) => const DevScreen()),
];

class DevScreen extends StatelessWidget {
  const DevScreen({super.key});

  static final _routeIndex = <String, String>{
    'Explore (map)': AppRoutes.explore,
    'City hub: Luxor': AppRoutes.city('luxor'),
    'Place: Karnak': AppRoutes.place('luxor-karnak'),
    'Explore today': AppRoutes.exploreToday,
    'Trips': AppRoutes.trips,
    'Plan a trip': AppRoutes.newTrip(cityId: 'luxor'),
    'Join by code': AppRoutes.joinByCode,
    'Public plans': AppRoutes.publicPlans,
    'Trip (demo)': AppRoutes.trip('demo'),
    'Meeting point (demo)': AppRoutes.tripMeet('demo'),
    'Invite deep link': AppRoutes.invite('ABC123'),
    'Snap and Listen': AppRoutes.snap,
    'Passport': AppRoutes.passport,
    'Profile': AppRoutes.profile,
    'Settings': AppRoutes.settings,
    'Owner: featuring': AppRoutes.ownerFeaturing,
  };

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionState>();
    final settings = context.watch<SettingsState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Developer tools')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const SectionTitle('Session'),
          Text('status: ${session.status.name}\nuid: ${session.uid}\nrole: ${session.role?.name}\n'
              'emulators: ${AppConfig.useEmulators}'),
          const SectionTitle('Language'),
          SwitchListTile(
            title: const Text('Arabic (RTL)'),
            value: settings.isArabic,
            onChanged: (_) => settings.toggleLanguage(),
          ),
          const SectionTitle('Location (demo mode)'),
          const LocationSimControls(),
          const SectionTitle('Route index'),
          for (final e in _routeIndex.entries)
            ListTile(
              dense: true,
              title: Text(e.key),
              subtitle: Text(e.value),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(e.value),
            ),
        ],
      ),
    );
  }
}
