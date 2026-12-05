import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/widgets.dart';
import '../join/screens/join_requests_screen.dart';
import '../join/screens/public_plans_screen.dart';
import '../meeting_point/screens/meeting_point_screen.dart';
import '../reviews/screens/trip_feedback_screen.dart';
import 'screens/create_trip_screen.dart';
import 'screens/day_plan_screen.dart';
import 'screens/invite_landing_screen.dart';
import 'screens/invite_screen.dart';
import 'screens/join_code_screen.dart';
import 'screens/live_plan_screen.dart';
import 'screens/my_trips_screen.dart';

/// OWNER: Mahmoud Ashraf. The Trips tab and everything under it.
/// Replace each PlaceholderScreen with your real screen by changing its
/// builder. Paths are relative to /trips.
final GoRoute tripsRoute = GoRoute(
  path: AppRoutes.trips,
  builder: (_, _) => const MyTripsScreen(),
  routes: [
    // Static segments MUST come before ':tripId' so "new" isn't read as an ID.
    GoRoute(
      path: 'new', // /trips/new?cityId=luxor
      builder: (_, state) => CreateTripScreen(cityId: state.uri.queryParameters['cityId']),
    ),
    GoRoute(
      path: 'join', // /trips/join
      builder: (_, _) => const JoinCodeScreen(),
    ),
    GoRoute(
      path: 'public', // /trips/public?cityId=cairo
      builder: (_, state) => PublicPlansScreen(cityId: state.uri.queryParameters['cityId']),
    ),
    GoRoute(
      path: ':tripId', // /trips/<id>: the live group plan
      builder: (_, state) => LivePlanScreen(tripId: state.pathParameters['tripId']!),
      routes: [
        GoRoute(
          path: 'plan',
          builder: (_, state) => DayPlanScreen(tripId: state.pathParameters['tripId']!),
        ),
        GoRoute(
          path: 'invite',
          builder: (_, state) => InviteScreen(tripId: state.pathParameters['tripId']!),
        ),
        GoRoute(
          path: 'requests',
          builder: (_, state) => JoinRequestsScreen(tripId: state.pathParameters['tripId']!),
        ),
        GoRoute(
          path: 'meet',
          parentNavigatorKey: rootNavigatorKey, // full-screen map
          builder: (_, state) => MeetingPointScreen(tripId: state.pathParameters['tripId']!),
        ),
        GoRoute(
          path: 'album',
          builder: (_, state) => PlaceholderScreen(
            title: 'Egyptures',
            owner: 'Mahmoud Ashraf',
            figure: 'Fig. 12',
            description: 'Trip album, + Add photos, "Who can see this photo?" sheet (PhotoRepository).',
            params: {'tripId': state.pathParameters['tripId']},
          ),
        ),
        GoRoute(
          path: 'feedback', // screen owned by Magdy
          builder: (_, state) => TripFeedbackScreen(tripId: state.pathParameters['tripId']!),
        ),
      ],
    ),
  ],
);

/// Routes outside the tab shell.
final List<RouteBase> tripsTopLevelRoutes = [
  // egyptory://invite/<code> deep link (Android intent-filter / iOS URL scheme)
  GoRoute(
    path: '/invite/:code',
    builder: (_, state) => InviteLandingScreen(code: state.pathParameters['code']!),
  ),
];
