import 'package:egyptory/core/models/enums.dart';
import 'package:egyptory/core/router/routes.dart';
import 'package:egyptory/core/router/session_redirect.dart';
import 'package:egyptory/core/state/session_state.dart';
import 'package:flutter_test/flutter_test.dart';

String? go(SessionStatus s, String location, [UserRole? role]) =>
    sessionRedirect(status: s, role: role, uri: Uri.parse(location));

void main() {
  group('sessionRedirect', () {
    test('unknown session shows splash', () {
      expect(go(SessionStatus.unknown, AppRoutes.splash), isNull);
      expect(go(SessionStatus.unknown, AppRoutes.explore), startsWith(AppRoutes.splash));
    });

    test('signed out lands on welcome and remembers the deep link', () {
      expect(go(SessionStatus.signedOut, AppRoutes.welcome), isNull);
      expect(go(SessionStatus.signedOut, AppRoutes.signIn), isNull);
      expect(go(SessionStatus.signedOut, AppRoutes.signUp), isNull);
      expect(go(SessionStatus.signedOut, AppRoutes.explore), startsWith(AppRoutes.welcome));
      final r = go(SessionStatus.signedOut, AppRoutes.invite('ABC123'))!;
      expect(Uri.parse(r).path, AppRoutes.welcome);
      expect(Uri.parse(r).queryParameters['from'], AppRoutes.invite('ABC123'));
    });

    test('a signed-out deep link keeps ?from= through welcome, sign-in and sign-up', () {
      final from = Uri.encodeComponent('/invite/ABC123');
      for (final page in [AppRoutes.welcome, AppRoutes.signIn, AppRoutes.signUp]) {
        // Staying on the page (no redirect) keeps the query string intact.
        expect(go(SessionStatus.signedOut, '$page?from=$from'), isNull, reason: page);
      }
      // After sign-in from any of them the original deep link is resumed.
      for (final page in [AppRoutes.welcome, AppRoutes.signIn, AppRoutes.signUp]) {
        expect(go(SessionStatus.ready, '$page?from=$from', UserRole.traveler), '/invite/ABC123', reason: page);
      }
      // The welcome/sign-in pages themselves are never remembered as `from`.
      expect(go(SessionStatus.signedOut, AppRoutes.signIn), isNull);
      expect(go(SessionStatus.unknown, AppRoutes.welcome), startsWith(AppRoutes.splash));
    });

    test('signed-in user does not stay on welcome', () {
      expect(go(SessionStatus.ready, AppRoutes.welcome, UserRole.traveler), AppRoutes.explore);
      expect(go(SessionStatus.ready, AppRoutes.welcome, UserRole.restaurantOwner), AppRoutes.ownerListing);
      expect(go(SessionStatus.needsProfile, AppRoutes.welcome), AppRoutes.onboarding);
    });

    test('signed in without profile must onboard', () {
      expect(go(SessionStatus.needsProfile, AppRoutes.explore), AppRoutes.onboarding);
      expect(go(SessionStatus.needsProfile, AppRoutes.onboarding), isNull);
    });

    test('ready traveler leaves auth pages and resumes deep link', () {
      expect(go(SessionStatus.ready, AppRoutes.signIn, UserRole.traveler), AppRoutes.explore);
      expect(
        go(SessionStatus.ready, '${AppRoutes.signIn}?from=${Uri.encodeComponent('/invite/ABC123')}', UserRole.traveler),
        '/invite/ABC123',
      );
      expect(go(SessionStatus.ready, AppRoutes.trip('t1'), UserRole.traveler), isNull);
    });

    test('travelers cannot open the owner area', () {
      expect(go(SessionStatus.ready, AppRoutes.ownerFeaturing, UserRole.traveler), AppRoutes.explore);
    });

    test('restaurant owners stay inside /owner*', () {
      for (final path in [AppRoutes.ownerListing, AppRoutes.ownerFeaturing, AppRoutes.ownerReviews, AppRoutes.ownerProfile]) {
        expect(go(SessionStatus.ready, path, UserRole.restaurantOwner), isNull, reason: path);
      }
      for (final path in [AppRoutes.explore, AppRoutes.trips, AppRoutes.passport, AppRoutes.profile, AppRoutes.snap]) {
        expect(go(SessionStatus.ready, path, UserRole.restaurantOwner), AppRoutes.ownerListing, reason: path);
      }
    });

    test('restaurant owners are kept in the owner area', () {
      expect(go(SessionStatus.ready, AppRoutes.explore, UserRole.restaurantOwner), AppRoutes.ownerListing);
      expect(go(SessionStatus.ready, AppRoutes.ownerReviews, UserRole.restaurantOwner), isNull);
      expect(go(SessionStatus.ready, AppRoutes.settings, UserRole.restaurantOwner), isNull);
      expect(go(SessionStatus.ready, AppRoutes.onboarding, UserRole.restaurantOwner), AppRoutes.ownerListing);
    });

    test('egyptory://invite/CODE deep links open the invite screen', () {
      expect(go(SessionStatus.ready, 'egyptory://invite/K7PQ2M', UserRole.traveler), '/invite/K7PQ2M');
      expect(go(SessionStatus.ready, '/K7PQ2M', UserRole.traveler), '/invite/K7PQ2M');
      expect(go(SessionStatus.ready, '/invite/K7PQ2M', UserRole.traveler), isNull);
      expect(go(SessionStatus.ready, AppRoutes.trips, UserRole.traveler), isNull);
      // signed out: sign in first, then resume the invite
      expect(go(SessionStatus.signedOut, 'egyptory://invite/K7PQ2M'),
          '${AppRoutes.welcome}?from=${Uri.encodeComponent('/invite/K7PQ2M')}');
    });
  });
}
