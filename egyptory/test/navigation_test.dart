import 'package:egyptory/app.dart';
import 'package:egyptory/core/services/local_cache.dart';
import 'package:egyptory/features/notifications/notification_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

/// Opening a screen from another tab on top of a full-screen page used to
/// crash the navigator ("!keyReservation.contains(key)"). Pushes and the dev
/// route index now use `go`.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<GoRouter> start(WidgetTester tester) async {
    final f = FakeFirebaseFirestore();
    await f.doc('users/me').set({'displayName': 'Me', 'role': 'traveler'});
    await tester.pumpWidget(EgyptoryApp(
      auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'me')),
      firestore: f,
      cache: MemoryLocalCache(),
      notifications: NoopNotificationService(),
    ));
    await tester.pumpAndSettle();
    tester.takeException(); // the Explore start screen is checked by its own tests
    return GoRouter.of(tester.element(find.byType(Scaffold).first));
  }

  final cases = {
    'a push opened over the meeting point map': ('/trips/demo/meet', '/trips/demo'),
    'a push opened over developer tools': ('/dev', '/trips/demo/requests'),
    'a push opened from another tab': ('/explore', '/trips/demo'),
  };
  for (final MapEntry(key: name, value: (from, to)) in cases.entries) {
    testWidgets('$name lands on the screen without crashing', (tester) async {
      final router = await start(tester);
      router.go('/profile/settings');
      await tester.pumpAndSettle();
      if (from == '/dev') {
        router.push(from);
      } else {
        router.go(from);
      }
      // Developer tools keeps animating (its tester tiles), so don't wait to settle.
      await tester.pump(const Duration(seconds: 1));
      openPushRoute(router, to);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(router.routerDelegate.currentConfiguration.uri.path, to);
    });
  }
}
