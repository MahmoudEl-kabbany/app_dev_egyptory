import 'package:go_router/go_router.dart';

import '../../core/router/routes.dart';
import 'screens/onboarding_screen.dart';
import 'screens/sign_in_screen.dart';
import 'screens/welcome_screen.dart';

/// OWNER: Mahmoud Magdy. Top-level auth routes (outside the tab shell).
final List<RouteBase> authRoutes = [
  GoRoute(path: AppRoutes.welcome, builder: (_, _) => const WelcomeScreen()),
  GoRoute(path: AppRoutes.signIn, builder: (_, _) => const SignInScreen()),
  GoRoute(path: AppRoutes.signUp, builder: (_, _) => const SignInScreen(isSignUp: true)),
  GoRoute(path: AppRoutes.onboarding, builder: (_, _) => const OnboardingScreen()),
];
