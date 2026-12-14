import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/app.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/services/local_cache.dart';
import 'package:egyptory/features/notifications/notification_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  // Dialog titles use PosterTitle, which upper-cases.
  final removeTitle = find.textContaining(RegExp('remove this stop', caseSensitive: false));

  Future<FakeFirebaseFirestore> seed({String status = 'planning', String access = 'vote'}) async {
    final f = FakeFirebaseFirestore();
    await f.doc('users/bob').set({'displayName': 'Bob', 'role': 'traveler'});
    await f.doc('publicProfiles/bob').set({'displayName': 'Bob', 'role': 'traveler'});
    await f.doc('cities/luxor').set({'nameEn': 'Luxor', 'nameAr': 'الأقصر'});
    await f.doc('places/karnak').set({
      'cityId': 'luxor',
      'nameEn': 'Karnak Temple',
      'nameAr': 'الكرنك',
      'location': const GeoPoint(25.7188, 32.6573),
    });
    await f.doc('trips/t1').set({
      'cityId': 'luxor',
      'title': 'Luxor weekend',
      'organizerId': 'alice',
      'memberIds': ['alice', 'bob'],
      'status': status,
      'visibility': 'private',
      'dayCount': 1,
      'startDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 2))),
    });
    await f.doc('trips/t1/members/bob').set({'access': access, 'tastes': []});
    await f.doc('trips/t1/members/alice').set({'access': 'organizer', 'tastes': []});
    await f.doc('trips/t1/stops/s1').set({
      'dayIndex': 0,
      'order': 0,
      'placeId': 'karnak',
      'placeName': 'Karnak Temple',
      'startTime': '09:00',
      'durationMin': 120,
      'proposedBy': 'ai',
    });
    return f;
  }

  Future<void> openTrip(WidgetTester tester, FakeFirebaseFirestore f) async {
    await tester.pumpWidget(
      EgyptoryApp(
        auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'bob')),
        firestore: f,
        cache: MemoryLocalCache(),
        notifications: NoopNotificationService(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trips'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Luxor weekend'));
    await tester.pumpAndSettle();
  }

  testWidgets('member sees the stop and a Boost tap writes a vote', (tester) async {
    final f = await seed();
    await openTrip(tester, f);
    expect(find.textContaining('Proposed by AI'), findsOneWidget);
    expect(find.textContaining('voted 0 of 2'), findsOneWidget);

    await tester.tap(find.text('Boost'));
    await tester.pumpAndSettle();
    final vote = await f.doc('trips/t1/votes/s1_bob').get();
    expect(vote.data()?['type'], 'boost');
    expect(find.textContaining('voted 1 of 2'), findsOneWidget);
    expect(find.text('Boosted by Bob'), findsOneWidget); // replaces "Proposed by AI"
  });

  testWidgets('locked plan disables voting', (tester) async {
    final f = await seed(status: 'locked');
    await openTrip(tester, f);
    expect(find.text('Plan locked'), findsOneWidget);
    await tester.tap(find.text('Boost'));
    await tester.pumpAndSettle();
    expect((await f.doc('trips/t1/votes/s1_bob').get()).exists, isFalse);
    expect(find.byIcon(Icons.drag_indicator), findsNothing);
  });

  testWidgets('trip header uses member photos when available and falls back to initials', (tester) async {
    const url = 'https://example.test/trip-avatar.png';
    final f = await seed();
    await f.doc('publicProfiles/alice').set({'displayName': 'Alice'});
    final member = Db(f).publicProfile('bob');
    await openTrip(tester, f);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);

    await member.update({'photoUrl': url});
    await tester.pumpAndSettle();
    final picture = find.byWidgetPredicate((widget) => widget is Image && widget.image == const NetworkImage(url));
    expect(picture, findsOneWidget);
    expect(find.text('A'), findsOneWidget);

    await member.update({'photoUrl': null});
    await tester.pumpAndSettle();
    expect(picture, findsNothing);
    expect(find.text('B'), findsOneWidget);
  });

  testWidgets('editor removes a stop with a long press, after confirming', (tester) async {
    final f = await seed(access: 'edit');
    await openTrip(tester, f);

    await tester.longPress(find.text('Karnak Temple').first);
    await tester.pumpAndSettle();
    expect(removeTitle, findsOneWidget);
    // Cancel keeps it
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(removeTitle, findsNothing);
    expect((await f.collection('trips/t1/stops').get()).docs, hasLength(1));

    await tester.longPress(find.text('Karnak Temple').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect((await f.collection('trips/t1/stops').get()).docs, isEmpty);
  });

  testWidgets('a voter cannot remove stops by long press', (tester) async {
    final f = await seed();
    await openTrip(tester, f);
    await tester.longPress(find.text('Karnak Temple').first);
    await tester.pumpAndSettle();
    expect(removeTitle, findsNothing);
  });

  testWidgets('a trip without featured places excludes them from Add stop', (tester) async {
    final f = await seed(access: 'edit');
    await f.doc('trips/t1').update({'noFeatured': true});
    for (final (id, name, featured) in [('nile-terrace', 'Nile Terrace', true), ('local-cafe', 'Local Cafe', false)]) {
      await f.doc('places/$id').set({
        'cityId': 'luxor',
        'nameEn': name,
        'type': 'restaurant',
        'location': const GeoPoint(25.7, 32.6),
        'featured': featured,
      });
    }
    await openTrip(tester, f);
    await tester.ensureVisible(find.text('Add stop'));
    await tester.tap(find.text('Add stop'));
    await tester.pumpAndSettle();
    expect(find.text('Local Cafe'), findsOneWidget);
    expect(find.text('Nile Terrace'), findsNothing);
  });

  testWidgets('Plan a trip: back button, and Generate without a city flags the picker', (tester) async {
    final f = await seed();
    await tester.pumpWidget(
      EgyptoryApp(
        auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'bob')),
        firestore: f,
        cache: MemoryLocalCache(),
        notifications: NoopNotificationService(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trips'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan a trip'));
    await tester.pumpAndSettle();

    expect(find.text('Choose a city first'), findsNothing);
    await tester.tap(find.text('Generate my plan'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a city first'), findsOneWidget);
    expect((await f.collection('trips').get()).docs, hasLength(1)); // nothing created

    await tester.tap(find.text('Luxor').first); // picking a city clears the hint
    await tester.pumpAndSettle();
    expect(find.text('Choose a city first'), findsNothing);

    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Generate my plan'), findsNothing);
    expect(find.text('Luxor weekend'), findsOneWidget); // back on My trips
  });
}
