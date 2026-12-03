import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/widgets.dart';
import '../reviews/screens/trip_feedback_screen.dart';

/// OWNER: Mahmoud Ashraf. The Trips tab and everything under it.
/// Replace each PlaceholderScreen with your real screen by changing its
/// builder. Paths are relative to /trips.
final GoRoute tripsRoute = GoRoute(
  path: AppRoutes.trips,
  builder: (_, _) => PlaceholderScreen(
    title: 'Your trips',
    owner: 'Mahmoud Ashraf',
    showAppBar: false,
    description: 'Upcoming and past trips (TripRepository.watchMyTrips). Buttons: plan a trip, join with a code, join a public trip.',
    links: {
      'Plan a trip (Luxor)': AppRoutes.newTrip(cityId: 'luxor'),
      'Join with a code': AppRoutes.joinByCode,
      'Join a trip (public plans)': AppRoutes.publicPlans,
      'Open demo trip': AppRoutes.trip('demo'),
    },
  ),
  routes: [
    // Static segments MUST come before ':tripId' so "new" isn't read as an ID.
    GoRoute(
      path: 'new', // /trips/new?cityId=luxor
      builder: (_, state) => PlaceholderScreen(
        title: 'Plan your trip',
        owner: 'Mahmoud Ashraf (form) + Rana Ali (AI plan)',
        figure: 'Fig. 2',
        description: 'Days, group, everyone\'s tastes, premium no-featured toggle. "Generate my plan" → '
            'TripRepository.createTrip then PlannerService.generatePlan → replaceStops.',
        params: {'cityId': state.uri.queryParameters['cityId']},
      ),
    ),
    GoRoute(
      path: 'join', // /trips/join
      builder: (_, _) => const PlaceholderScreen(
        title: 'Join with a code',
        owner: 'Mahmoud Ashraf',
        description: 'Type or scan (mobile_scanner) the 6-character code → TripRepository.joinByCode.',
      ),
    ),
    GoRoute(
      path: 'public', // /trips/public
      builder: (_, _) => const PlaceholderScreen(
        title: 'Join a trip',
        owner: 'Mahmoud Ashraf (+ Rana: MatchingService)',
        figure: 'Fig. 7',
        description: 'Tabs: For you (AI) / All public plans / Solo travelers. Filter by hard rules in code, '
            'rank with MatchingService.rankPlans, show the one-line reason. "Request to join".',
      ),
    ),
    GoRoute(
      path: ':tripId', // /trips/<id>: the live group plan
      builder: (_, state) {
        final id = state.pathParameters['tripId']!;
        return PlaceholderScreen(
          title: 'Live plan',
          owner: 'Mahmoud Ashraf',
          figure: 'Fig. 3',
          description: 'Live stops stream, boost / veto, "X is editing…", conflicts, organizer "Lock plan".',
          params: {'tripId': id},
          links: {
            'Day plan': AppRoutes.tripPlan(id),
            'Invite friends': AppRoutes.tripInvite(id),
            'Join requests': AppRoutes.tripRequests(id),
            'Meeting point': AppRoutes.tripMeet(id),
            'Egyptures album': AppRoutes.tripAlbum(id),
            'Trip feedback (Magdy)': AppRoutes.tripFeedback(id),
          },
        );
      },
      routes: [
        GoRoute(
          path: 'plan',
          builder: (_, state) => PlaceholderScreen(
            title: 'Day plan',
            owner: 'Mahmoud Ashraf (+ Rana: ordering)',
            figure: 'Fig. 4',
            description: 'Day tabs, timeline of stops with walking minutes, "Rebuild from here", "Invite friends".',
            params: {'tripId': state.pathParameters['tripId']},
          ),
        ),
        GoRoute(
          path: 'invite',
          builder: (_, state) => PlaceholderScreen(
            title: 'Invite friends',
            owner: 'Mahmoud Ashraf',
            description: 'Show code + QR, share link egyptory://invite/<code> (share_plus), choose edit/vote/view access.',
            params: {'tripId': state.pathParameters['tripId']},
          ),
        ),
        GoRoute(
          path: 'requests',
          builder: (_, state) => PlaceholderScreen(
            title: 'Join requests',
            owner: 'Mahmoud Ashraf (+ Magdy: ProfileCard)',
            figure: 'Fig. 8',
            description: 'Pending requests with ProfileCard(uid), match %, Accept / Reject (organizer only).',
            params: {'tripId': state.pathParameters['tripId']},
          ),
        ),
        GoRoute(
          path: 'meet',
          parentNavigatorKey: rootNavigatorKey, // full-screen map
          builder: (_, state) => PlaceholderScreen(
            title: 'Meeting point',
            owner: 'Mahmoud Ashraf',
            figure: 'Fig. 6',
            description: 'Map with members\' live positions (MemberLocationPublisher), distance + ETA (OsrmService), "AI fair point".',
            params: {'tripId': state.pathParameters['tripId']},
          ),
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
    builder: (_, state) => PlaceholderScreen(
      title: 'You\'re invited',
      owner: 'Mahmoud Ashraf',
      description: 'Show the trip preview and a "Join" button → TripRepository.joinByCode, then go to AppRoutes.trip(id).',
      params: {'code': state.pathParameters['code']},
    ),
  ),
];
