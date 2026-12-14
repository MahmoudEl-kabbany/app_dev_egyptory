import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/app.dart';
import 'package:egyptory/core/services/local_cache.dart';
import 'package:egyptory/core/widgets/avatars.dart';
import 'package:egyptory/features/matching/widgets/taste_sheet.dart';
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

    // No tastes saved yet: "What do you love?" opens before anything is scored.
    expect(find.text('WHAT DO YOU LOVE?'), findsOneWidget);
    for (final id in ['street-food', 'bazaars', 'night']) {
      final tile = find.byKey(ValueKey('taste_$id'));
      await tester.scrollUntilVisible(
        tile,
        200,
        scrollable: find.descendant(of: find.byType(TasteSheet), matching: find.byType(Scrollable)).first,
      );
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const ValueKey('tasteShow')));
    await tester.pumpAndSettle();

    expect(find.text('Old Cairo food walk'), findsOneWidget);
    expect(find.textContaining('1 of 4 joined'), findsOneWidget);
    expect(find.text('Street food · Bazaars · Night outings'), findsOneWidget);
    // Gemini isn't reachable in tests: the stub score (1 of 3 tastes shared).
    expect(find.text('33% match'), findsOneWidget);

    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(find.text('Traveler profile'), findsOneWidget);
    expect(find.text('Alice'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Request to join no longer asks for tastes: it sends the score shown.
    await tester.tap(find.text('Request to join'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);

    final req = (await f.doc('trips/t1/joinRequests/bob').get()).data()!;
    expect(req['status'], 'pending');
    expect(req['tastes'], ['street-food', 'bazaars', 'night']);
    expect(req['matchScore'], closeTo(1 / 3, 1e-9));
    expect(find.text('Cancel request'), findsOneWidget);
  });

  testWidgets('Not now: plans without scores, and a request without a score', (tester) async {
    final f = await seed();
    await pumpApp(tester, f, 'bob');
    await tester.tap(find.widgetWithText(OutlinedButton, 'Join a trip'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tasteNotNow')));
    await tester.pumpAndSettle();

    expect(find.text('Old Cairo food walk'), findsOneWidget);
    expect(find.textContaining('% match'), findsNothing);
    expect(find.byKey(const ValueKey('joinPickTastes')), findsOneWidget);

    await tester.tap(find.text('Request to join'));
    await tester.pumpAndSettle();
    final req = (await f.doc('trips/t1/joinRequests/bob').get()).data()!;
    expect(req['matchScore'], isNull);
    expect(req['tastes'], isEmpty);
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
    await tester.ensureVisible(find.text('Accept'));
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();

    final trip = (await f.doc('trips/t1').get()).data()!;
    expect(trip['memberIds'], ['alice', 'bob']);
    expect(trip['mergedTastes'], containsAll(['street-food', 'bazaars']));
    expect((await f.doc('trips/t1/members/bob').get()).data()!['tastes'], ['bazaars']);
    expect(find.text('No pending requests.'), findsOneWidget);
  });

  testWidgets('the organizer can open a requester profile and block or unblock them', (tester) async {
    final f = await seed();
    const photoUrl = 'https://example.test/requester.png';
    await f.doc('publicProfiles/bob').update({'photoUrl': photoUrl});
    await f.doc('trips/t1/joinRequests/bob').set({
      'requesterId': 'bob', 'status': 'pending', 'createdAt': Timestamp.now(),
    });
    await pumpApp(tester, f, 'alice');
    await tester.tap(find.text('Old Cairo food walk'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Join requests'));
    await tester.pumpAndSettle();

    expect(find.byWidgetPredicate((w) => w is InitialsAvatar && w.photoUrl == photoUrl), findsOneWidget);
    await tester.tap(find.text('View profile'));
    await tester.pumpAndSettle();
    expect(find.text('Traveler profile'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);

    for (final (action, nextAction) in [('Block', 'Unblock'), ('Unblock', 'Block')]) {
      await tester.ensureVisible(find.text(action));
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, action));
      await tester.pumpAndSettle();
      expect(find.text(nextAction), findsOneWidget);
    }
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('View profile'), findsOneWidget);
    expect(find.text('Accept'), findsOneWidget);
    expect(find.text('Reject'), findsOneWidget);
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
