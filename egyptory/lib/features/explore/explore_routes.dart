import 'package:go_router/go_router.dart';

import '../../core/router/routes.dart';
import '../place/screens/place_screen.dart';
import 'screens/city_hub_screen.dart';
import 'screens/explore_home_screen.dart';
import 'screens/explore_today_screen.dart';

/// OWNER: Rana Ali. The Explore tab: Egypt map, city hub, Explore today,
/// place page. Paths are relative to /explore.
final GoRoute exploreRoute = GoRoute(
  path: AppRoutes.explore,
  builder: (_, _) => const ExploreHomeScreen(),
  routes: [
    GoRoute(
      path: 'city/:cityId', // /explore/city/luxor
      builder: (_, state) => CityHubScreen(cityId: state.pathParameters['cityId']!),
    ),
    GoRoute(
      path: 'today', // /explore/today
      builder: (_, state) => ExploreTodayScreen(cityId: state.uri.queryParameters['cityId']),
    ),
    GoRoute(
      path: 'place/:placeId', // /explore/place/<id>
      builder: (_, state) => PlaceScreen(placeId: state.pathParameters['placeId']!),
    ),
  ],
);
