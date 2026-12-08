import 'package:go_router/go_router.dart';

import '../../core/router/app_shell.dart';
import '../../core/router/routes.dart';
import '../profile/profile_routes.dart';
import '../profile/screens/profile_screen.dart';
import 'screens/owner_featuring_screen.dart';
import 'screens/owner_listing_screen.dart';
import 'screens/owner_reviews_screen.dart';

/// OWNER: Mahmoud Magdy. Restaurant owner area, with its own bottom bar
/// (Fig. 11). Only users with role restaurantOwner can reach it (see
/// session_redirect.dart) and the Firestore rules enforce ownership.
final StatefulShellRoute ownerShellRoute = StatefulShellRoute.indexedStack(
  builder: (context, state, shell) => OwnerShell(shell: shell),
  branches: [
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.ownerListing,
          builder: (_, _) => const OwnerListingScreen(),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.ownerFeaturing,
          builder: (_, _) => const OwnerFeaturingScreen(),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.ownerReviews,
          builder: (_, _) => const OwnerReviewsScreen(),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.ownerProfile,
          builder: (_, _) => const ProfileScreen(),
          routes: profileEditorRoutes(),
        ),
      ],
    ),
  ],
);
