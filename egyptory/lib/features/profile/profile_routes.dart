import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/widgets.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';

/// OWNER: Mahmoud Magdy. The Profile tab and everything under it.
/// Replace a PlaceholderScreen with your real screen by changing its builder.
final GoRoute profileRoute = GoRoute(
  path: AppRoutes.profile,
  builder: (_, _) => const ProfileScreen(),
  routes: [
    GoRoute(
      path: 'edit', // /profile/edit
      builder: (_, _) => const PlaceholderScreen(
        title: 'Edit profile',
        owner: 'Mahmoud Magdy',
        description: 'Photo, gender, age, nationality, languages, home city. Save via ProfileRepository.saveProfile.',
      ),
    ),
    GoRoute(
      path: 'privacy', // /profile/privacy
      builder: (_, _) => const PlaceholderScreen(
        title: 'Privacy',
        owner: 'Mahmoud Magdy',
        description: 'A "show this?" toggle per field (ProfileVisibility). Blocked users list.',
      ),
    ),
    GoRoute(
      path: 'settings', // /profile/settings (owners may open it too)
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const SettingsScreen(),
    ),
    GoRoute(
      path: 'user/:uid', // /profile/user/<uid>: someone else's public profile
      builder: (_, state) => PlaceholderScreen(
        title: 'Traveler',
        owner: 'Mahmoud Magdy',
        figure: 'Fig. 8',
        description: 'Public profile: shared details, plans joined, trip-mate rating and reviews. Block / report.',
        params: {'uid': state.pathParameters['uid']},
      ),
    ),
  ],
);
