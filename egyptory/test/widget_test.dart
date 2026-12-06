import 'package:egyptory/app.dart';
import 'package:egyptory/core/services/local_cache.dart';
import 'package:egyptory/features/notifications/notification_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Smoke tests: the whole app (providers + router + redirect) boots with fake
/// Firebase. Copy this setup to test your own screens.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Widget app({required MockFirebaseAuth auth, FakeFirebaseFirestore? firestore}) => EgyptoryApp(
        auth: auth,
        firestore: firestore ?? FakeFirebaseFirestore(),
        cache: MemoryLocalCache(),
        notifications: NoopNotificationService(),
      );

  testWidgets('signed-out user lands on the welcome screen', (tester) async {
    await tester.pumpWidget(app(auth: MockFirebaseAuth()));
    await tester.pumpAndSettle();
    expect(find.text('EVERY STONE\nHAS A STORY.'), findsOneWidget);
  });

  testWidgets('signed-in user without profile lands on onboarding', (tester) async {
    final auth = MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u1', email: 'a@b.c'));
    await tester.pumpWidget(app(auth: auth));
    await tester.pumpAndSettle();
    expect(find.text('SET UP YOUR\nPROFILE.'), findsOneWidget);
  });

  testWidgets('signed-in traveler sees the Trips tab', (tester) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.doc('users/u1').set({'displayName': 'Rana', 'role': 'traveler'});
    final auth = MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u1'));
    await tester.pumpWidget(app(auth: auth, firestore: firestore));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trips'));
    await tester.pumpAndSettle();
    expect(find.text('YOUR TRIPS'), findsOneWidget);
  });
}
