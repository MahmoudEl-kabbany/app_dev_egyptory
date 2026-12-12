import 'package:go_router/go_router.dart';

import '../../core/router/routes.dart';
import 'screens/city_album_screen.dart';
import 'screens/passport_screen.dart';

/// The Egyptures album of one city, opened from a Passport thumbnail. Lives
/// under the Passport tab, so the bottom bar stays and back returns to it.
String passportAlbumPath(String cityId) => '${AppRoutes.passport}/album/$cityId';

final GoRoute passportRoute = GoRoute(
  path: AppRoutes.passport,
  builder: (_, _) => const PassportScreen(),
  routes: [GoRoute(path: 'album/:cityId', builder: (_, s) => CityAlbumScreen(cityId: s.pathParameters['cityId']!))],
);
