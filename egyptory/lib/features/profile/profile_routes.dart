import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/router/routes.dart';
import 'screens/blocked_users_screen.dart';
import 'screens/profile_editor.dart';
import 'screens/profile_screen.dart';
import 'screens/public_profile_screen.dart';
import 'screens/settings_screen.dart';

/// OWNER: Mahmoud Magdy. The Profile tab and everything under it.
/// Replace a PlaceholderScreen with your real screen by changing its builder.
final GoRoute profileRoute = GoRoute(
  path: AppRoutes.profile,
  builder: (_, _) => const ProfileScreen(),
  routes: [
    ...profileEditorRoutes(),
    GoRoute(
      path: 'settings', // /profile/settings (owners may open it too)
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const SettingsScreen(),
    ),
    GoRoute(path: 'blocked', parentNavigatorKey: rootNavigatorKey, builder: (_, _) => const BlockedUsersScreen()),
    GoRoute(
      path: 'user/:uid', // /profile/user/<uid>: someone else's public profile
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => PublicProfileScreen(uid: state.pathParameters['uid']!),
    ),
  ],
);

List<GoRoute> profileEditorRoutes() => [
  GoRoute(
    path: 'edit',
    parentNavigatorKey: rootNavigatorKey,
    builder: (_, _) => const ProfileEditorRoute(ProfileMode.edit),
  ),
  GoRoute(
    path: 'privacy',
    parentNavigatorKey: rootNavigatorKey,
    builder: (_, _) => const ProfileEditorRoute(ProfileMode.privacy),
  ),
];
