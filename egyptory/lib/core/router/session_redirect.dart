import '../models/enums.dart';
import '../state/session_state.dart';
import 'routes.dart';

/// Protected-route logic as a pure function so it can be unit tested
/// (test/router_redirect_test.dart). Returns where to go, or null to stay.
///
/// Rules (proposal 5B: "protected routes that redirect by role"):
///  * unknown session        → splash
///  * signed out             → welcome (remembering `from` so deep links resume
///                             through sign-in and sign-up)
///  * signed in, no profile  → onboarding
///  * restaurant owner       → only /owner/*, settings and /dev
///  * traveler               → never /owner/*
///
/// UI checks are for convenience only. Firestore rules enforce the real
/// permissions.
String? sessionRedirect({
  required SessionStatus status,
  required UserRole? role,
  required Uri uri,
}) {
  final loc = uri.path;
  final isAuthPage = loc == AppRoutes.welcome || loc == AppRoutes.signIn || loc == AppRoutes.signUp;
  final isDev = loc.startsWith(AppRoutes.dev);

  switch (status) {
    case SessionStatus.unknown:
      return loc == AppRoutes.splash ? null : _withFrom(AppRoutes.splash, uri);
    case SessionStatus.signedOut:
      if (isAuthPage || isDev) return null;
      return _withFrom(AppRoutes.welcome, uri);
    case SessionStatus.needsProfile:
      return loc == AppRoutes.onboarding ? null : AppRoutes.onboarding;
    case SessionStatus.ready:
      final home = role == UserRole.restaurantOwner ? AppRoutes.ownerListing : AppRoutes.explore;
      if (isAuthPage || loc == AppRoutes.onboarding || loc == AppRoutes.splash) {
        final from = uri.queryParameters['from'];
        return (from != null && from.startsWith('/') && !from.startsWith(AppRoutes.splash)) ? from : home;
      }
      final inOwnerArea = loc.startsWith('/owner');
      if (role == UserRole.restaurantOwner) {
        final allowed = inOwnerArea || isDev || loc == AppRoutes.settings;
        return allowed ? null : home;
      }
      return inOwnerArea ? home : null;
  }
}

/// Appends `?from=<original location>` so we can return after sign-in.
String _withFrom(String target, Uri original) {
  final from = original.queryParameters['from'] ?? original.toString();
  if (from == '/' ||
      from.startsWith(AppRoutes.welcome) ||
      from.startsWith(AppRoutes.signIn) ||
      from.startsWith(AppRoutes.splash)) {
    return target;
  }
  return Uri(path: target, queryParameters: {'from': from}).toString();
}
