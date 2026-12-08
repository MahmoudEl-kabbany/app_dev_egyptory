import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/state/session_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widget_gallery_screen.dart';
import '../../core/widgets/widgets.dart';
import '../meeting_point/widgets/location_sim_sheet.dart';
import '../planner/widgets/osrm_check_tile.dart';
import '../planner/widgets/planner_tester_tile.dart';

/// SHARED (debug builds only). Developer tools: location simulator for the
/// two-emulator demo, session info, OSRM and planner checks, and an index of
/// every route so you can jump straight to the screen you're building.
/// Open it from Settings → Developer tools, or `context.push(AppRoutes.dev)`.
final List<RouteBase> devRoutes = [
  GoRoute(path: AppRoutes.dev, builder: (_, _) => const DevScreen()),
  // Widget gallery (Rana): every theme token, widget and button state, EN/AR.
  GoRoute(
    path: widgetGalleryPath,
    builder: (_, _) => const WidgetGalleryScreen(),
  ),
];

/// Location of the widget gallery. Kept here (not in AppRoutes) so adding the
/// debug gallery doesn't touch the shared routes file.
const widgetGalleryPath = '/dev/gallery';

class DevScreen extends StatelessWidget {
  const DevScreen({super.key});

  static final _routeIndex = <String, String>{
    'Widget gallery': widgetGalleryPath,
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
    return Scaffold(
      appBar: AppBar(title: const Text('Developer tools')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const SectionTitle('Session'),
          Text(
            'status: ${session.status.name}\nuid: ${session.uid}\nrole: ${session.role?.name}\n'
            'emulators: ${AppConfig.useEmulators}',
          ),
          const SectionTitle('Location (demo mode)'),
          const LocationSimControls(),
          const OsrmCheckTile(),
          const PlannerTesterTile(),
          const SectionTitle('Route index'),
          for (final e in _routeIndex.entries)
            ListTile(
              dense: true,
              title: Text(e.key),
              subtitle: Text(e.value),
              trailing: const Icon(Icons.chevron_right),
              // go, not push: pushing a screen from another tab on top of
              // this full-screen page stacks a second copy of the tab layout
              // and crashes the navigator.
              onTap: () => context.go(e.value),
            ),
        ],
      ),
    );
  }
}
