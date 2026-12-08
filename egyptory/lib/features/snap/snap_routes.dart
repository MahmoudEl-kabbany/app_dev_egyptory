import 'package:go_router/go_router.dart';

import '../../core/router/routes.dart';
import 'screens/snap_location_screen.dart';
import 'screens/snap_screen.dart';
import 'screens/snap_warm_cache_screen.dart';
import 'snap_paths.dart';

/// OWNER: Rana Ali. Snap and Listen: full screen above the tab bar (opened
/// from the gold camera button, the city hub and the place page).
///   /snap               Snap and Listen (`?placeId=` from the place page)
///   /snap/location      the location map (simulate where you are)
///   /snap/warm          developer tool: warm the narration cache
final List<RouteBase> snapRoutes = [
  GoRoute(
    path: AppRoutes.snap,
    builder: (_, s) => SnapScreen(placeId: s.uri.queryParameters['placeId']),
  ),
  GoRoute(path: SnapPaths.location, builder: (_, _) => const SnapLocationScreen()),
  GoRoute(path: SnapPaths.warmCache, builder: (_, _) => const SnapWarmCacheScreen()),
];
