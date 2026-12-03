import 'package:go_router/go_router.dart';

import '../../core/router/routes.dart';
import '../../core/widgets/widgets.dart';
import '../place/screens/place_screen.dart';
import 'screens/explore_home_screen.dart';

/// OWNER: Rana Ali. The Explore tab: Egypt map, city hub, Explore today,
/// place page. Paths are relative to /explore.
final GoRoute exploreRoute = GoRoute(
  path: AppRoutes.explore,
  builder: (_, _) => const ExploreHomeScreen(),
  routes: [
    GoRoute(
      path: 'city/:cityId', // /explore/city/luxor
      builder: (_, state) {
        final cityId = state.pathParameters['cityId']!;
        return PlaceholderScreen(
          title: 'City hub',
          owner: 'Rana Ali',
          description: 'City poster, places on a zoomed map (PlacesRepository.watchPlacesInCity), '
              '"Plan a trip here", "Explore today".',
          params: {'cityId': cityId},
          links: {
            'Plan a trip here': AppRoutes.newTrip(cityId: cityId),
            'Explore today': AppRoutes.exploreToday,
            'Karnak Temple (seed)': AppRoutes.place('luxor-karnak'),
          },
        );
      },
    ),
    GoRoute(
      path: 'today', // /explore/today
      builder: (_, _) => const PlaceholderScreen(
        title: 'Explore today',
        owner: 'Rana Ali',
        description: 'A one-day route from where the user stands (LocationService), by district, time and mood. (Should)',
      ),
    ),
    GoRoute(
      path: 'place/:placeId', // /explore/place/<id>
      builder: (_, state) => PlaceScreen(placeId: state.pathParameters['placeId']!),
    ),
  ],
);
