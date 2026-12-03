import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_routes.dart';
import '../../features/dev/dev_routes.dart';
import '../../features/explore/explore_routes.dart';
import '../../features/passport/passport_routes.dart';
import '../../features/profile/profile_routes.dart';
import '../../features/restaurants/restaurants_routes.dart';
import '../../features/snap/snap_routes.dart';
import '../../features/trips/trips_routes.dart';
import '../state/session_state.dart';
import '../widgets/widgets.dart';
import 'app_shell.dart';
import 'routes.dart';
import 'session_redirect.dart';

/// Root navigator key: use it for full-screen routes that must cover the
/// bottom bar (`parentNavigatorKey: rootNavigatorKey`).
final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Builds the app router. You normally DON'T edit this file: add your routes
/// to your feature's `*_routes.dart` instead. This file only composes them.
GoRouter createRouter(SessionState session) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.explore,
    refreshListenable: session,
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) => sessionRedirect(
      status: session.status,
      role: session.role,
      uri: state.uri,
    ),
    errorBuilder: (context, state) => PlaceholderScreen(
      title: 'Not found',
      owner: 'everyone',
      description: 'No route for ${state.uri}. Check AppRoutes and your feature routes file.',
      links: const {'Home': AppRoutes.explore},
    ),
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const _SplashScreen()),

      // Auth: sign-in, sign-up, onboarding (Magdy)
      ...authRoutes,

      // Traveler shell with bottom navigation. Branch order = tab order.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => TravelerShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [exploreRoute]), // Rana
          StatefulShellBranch(routes: [tripsRoute]), // Ashraf
          StatefulShellBranch(routes: [passportRoute]), // Magdy
          StatefulShellBranch(routes: [profileRoute]), // Magdy
        ],
      ),

      // Full-screen routes above the shell
      ...snapRoutes, // Rana
      ...tripsTopLevelRoutes, // Ashraf (invite deep link)

      // Restaurant owner area (Magdy)
      ownerShellRoute,

      if (kDebugMode) ...devRoutes,
    ],
  );
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: PosterTitle('Egyptory', size: 56)),
      );
}
