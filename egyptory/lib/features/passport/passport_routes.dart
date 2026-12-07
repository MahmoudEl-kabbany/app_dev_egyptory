import 'package:go_router/go_router.dart';

import '../../core/router/routes.dart';
import 'screens/passport_screen.dart';

final GoRoute passportRoute = GoRoute(path: AppRoutes.passport, builder: (_, _) => const PassportScreen());
