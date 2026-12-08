import 'package:go_router/go_router.dart';

import '../../core/router/app_shell.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/widgets.dart';
import '../profile/profile_routes.dart';
import '../profile/screens/profile_screen.dart';

/// OWNER: Mahmoud Magdy. Restaurant owner area, with its own bottom bar
/// (Fig. 11). Only users with role restaurantOwner can reach it (see
/// session_redirect.dart) and the Firestore rules enforce ownership.
final StatefulShellRoute ownerShellRoute = StatefulShellRoute.indexedStack(
  builder: (context, state, shell) => OwnerShell(shell: shell),
  branches: [
    StatefulShellBranch(routes: [
      GoRoute(
        path: AppRoutes.ownerListing,
        builder: (_, _) => const PlaceholderScreen(
          title: 'Your listing',
          owner: 'Mahmoud Magdy',
          showAppBar: false,
          description: 'Manage the restaurant listing (RestaurantRepository.watchOwnedBy / save).',
        ),
      ),
    ]),
    StatefulShellBranch(routes: [
      GoRoute(
        path: AppRoutes.ownerFeaturing,
        builder: (_, _) => const PlaceholderScreen(
          title: 'Featuring',
          owner: 'Mahmoud Magdy',
          figure: 'Fig. 11',
          showAppBar: false,
          description: 'Stats (plans this week, page taps, rating) and "Request a new featuring period".',
        ),
      ),
    ]),
    StatefulShellBranch(routes: [
      GoRoute(
        path: AppRoutes.ownerReviews,
        builder: (_, _) => const PlaceholderScreen(
          title: 'Reviews',
          owner: 'Mahmoud Magdy',
          showAppBar: false,
          description: 'Read the restaurant\'s reviews (ReviewRepository.watchReviews(restaurant, id)).',
        ),
      ),
    ]),
    StatefulShellBranch(routes: [
      GoRoute(path: AppRoutes.ownerProfile, builder: (_, _) => const ProfileScreen(), routes: profileEditorRoutes()),
    ]),
  ],
);
