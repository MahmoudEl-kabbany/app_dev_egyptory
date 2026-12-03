import 'package:go_router/go_router.dart';

import '../../core/router/routes.dart';
import '../../core/widgets/widgets.dart';

/// OWNER: Mahmoud Magdy. Passport tab: check-ins and passport stamps.
final GoRoute passportRoute = GoRoute(
  path: AppRoutes.passport,
  builder: (_, _) => const PlaceholderScreen(
    title: 'Passport',
    owner: 'Mahmoud Magdy',
    showAppBar: false,
    description: 'Passport stamps for unlocked cities, check-in history, "X of 27 explored". '
        'Data: CheckInService.watchUnlockedCityIds / watchVisitedPlaceIds.',
  ),
);
