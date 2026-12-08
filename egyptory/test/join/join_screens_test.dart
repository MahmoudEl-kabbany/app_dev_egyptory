import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/app.dart';
import 'package:egyptory/core/services/local_cache.dart';
import 'package:egyptory/features/notifications/notification_service.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<FakeFirebaseFirestore> seed() async {
    final f = FakeFirebaseFirestore();
    for (final u in ['alice', 'bob']) {
      await f.doc('users/$u').set({'displayName': u == 'alice' ? 'Alice' : 'Bob', 'role': 'traveler', 'gender': 'male'});
      await f.doc('publicProfiles/$u').set({'displayName': u == 'alice' ? 'Alice' : 'Bob', 'role': 'traveler'});
    }
    await f.doc('cities/cairo').set({'nameEn': 'Cairo', 'nameAr': 'القاهرة', 'order': 1});
    await f.doc('trips/t1').set({
      'cityId': 'cairo', 'title': 'Old Cairo food walk', 'organizerId': 'alice', 'memberIds': ['alice'],
      'status': 'planning', 'visibility': 'public', 'dayCount': 1, 'mergedTastes': ['street-food'],
      'startDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 4))),
      'joinLimits': {'minAge': null, 'maxAge': null, 'maxMembers': 4},
    });
    await f.doc('trips/t1/members/alice').set({'access': 'organizer', 'tastes': ['street-food']});
    return f;
  }

  Future<void> pumpApp(WidgetTester tester, FakeFirebaseFirestore f, String uid) async {
    await tester.pumpWidget(EgyptoryApp(
      auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: uid)),
      firestore: f,
      cache: MemoryLocalCache(),
      notifications: NoopNotificationService(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trips'));
    await tester.pumpAndSettle();
  }

  testWidgets('a traveler finds a public plan and requests to join with their tastes', (tester) async {
    final f = await seed();
    await pumpApp(tester, f, 'bob');
    await tester.tap(find.widgetWithText(OutlinedButton, 'Join a trip'));
    await tester.pumpAndSettle();

    expect(find.text('Old Cairo food walk'), findsOneWidget);
    expect(find.textContaining('1 of 4 joined'), findsOneWidget);

    await tester.tap(find.text('Request to join'));
    await tester.pumpAndSettle();
    // no tastes saved yet: the picker opens first
    final sheet = find.byType(BottomSheet);
    await tester.tap(find.descendant(of: sheet, matching: find.text('Street food')));
    await tester.tap(find.descendant(of: sheet, matching: find.text('Save')));
    await tester.pumpAndSettle();

    final req = (await f.doc('trips/t1/joinRequests/bob').get()).data()!;
    expect(req['status'], 'pending');
    expect(req['tastes'], ['street-food']);
    expect(req['matchScore'], 1.0);
    expect(find.text('Cancel request'), findsOneWidget);
  });

  testWidgets('the organizer accepts a request and the requester becomes a member', (tester) async {
    final f = await seed();
    await f.doc('trips/t1/joinRequests/bob').set({
      'requesterId': 'bob', 'status': 'pending', 'tastes': ['bazaars'], 'matchScore': 0.86,
      'createdAt': Timestamp.now(),
    });
    await pumpApp(tester, f, 'alice');
    await tester.tap(find.text('Old Cairo food walk'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Join requests'));
    await tester.pumpAndSettle();

    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('86%'), findsOneWidget);
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();

    final trip = (await f.doc('trips/t1').get()).data()!;
    expect(trip['memberIds'], ['alice', 'bob']);
    expect(trip['mergedTastes'], containsAll(['street-food', 'bazaars']));
    expect((await f.doc('trips/t1/members/bob').get()).data()!['tastes'], ['bazaars']);
    expect(find.text('No pending requests.'), findsOneWidget);
  });

  testWidgets('a foreground push shows a banner whose Open action follows the route', (tester) async {
    String? opened;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showPushBanner(context,
                title: 'New join request', body: 'Bob wants to join', route: '/trips/t1/requests', open: (r) => opened = r),
            child: const Text('push'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('push'));
    await tester.pumpAndSettle(); // snack bar slides in
    expect(find.text('New join request'), findsOneWidget);
    await tester.tap(find.text('Open'));
    expect(opened, '/trips/t1/requests');
  });
}
