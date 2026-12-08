import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/app.dart';
import 'package:egyptory/core/services/local_cache.dart';
import 'package:egyptory/core/widgets/widgets.dart';
import 'package:egyptory/features/notifications/notification_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

/// Every group-trips screen on a small phone (360×640) at the largest font
/// scale the app allows (1.3, see app.dart), with long titles. (The UI is
/// English only.) Any overflow ("RenderFlex overflowed…") fails the test.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  const longTitle = 'Old Cairo food walk through the Fatimid markets and mosques';
  Future<FakeFirebaseFirestore> seed() async {
    final f = FakeFirebaseFirestore();
    await f.doc('users/me').set({'displayName': 'Mahmoud', 'role': 'traveler', 'gender': 'male', 'birthYear': 2000});
    for (final (u, n) in [('me', 'Mahmoud'), ('bob', 'Bob Alexander-Hamilton'), ('carol', 'Carol')]) {
      await f.doc('publicProfiles/$u').set({
        'displayName': n,
        'role': 'traveler',
        'languages': ['en', 'ar'],
      });
    }
    await f.doc('cities/cairo').set({
      'nameEn': 'Cairo',
      'nameAr': 'القاهرة',
      'order': 1,
      'center': const GeoPoint(30.05, 31.25),
    });
    await f.doc('places/muizz').set({
      'cityId': 'cairo',
      'nameEn': 'Al-Muizz Street',
      'nameAr': 'شارع المعز',
      'location': const GeoPoint(30.051, 31.2617),
    });
    await f.doc('places/azhar').set({
      'cityId': 'cairo',
      'nameEn': 'Al-Azhar Mosque',
      'nameAr': 'الجامع الأزهر',
      'location': const GeoPoint(30.0457, 31.2627),
      'featured': true,
    });
    final start = Timestamp.fromDate(DateTime.now().add(const Duration(days: 3)));
    await f.doc('trips/t1').set({
      'cityId': 'cairo',
      'title': longTitle,
      'organizerId': 'me',
      'memberIds': ['me', 'bob'],
      'status': 'planning',
      'visibility': 'public',
      'dayCount': 3,
      'startDate': start,
      'inviteCode': 'ABC234',
      'joinLimits': {'gender': 'female', 'minAge': 20, 'maxAge': 35, 'maxMembers': 6},
      'mergedTastes': ['street-food', 'bazaars', 'ancient-history'],
      'tasteConflicts': ['Bob skipped museums'],
      'meetingPoint': {
        'location': const GeoPoint(30.051, 31.2617),
        'label': 'Al-Muizz Street',
        'setBy': 'me',
        'placeId': 'muizz',
      },
    });
    await f.doc('inviteCodes/ABC234').set({'tripId': 't1', 'createdBy': 'me', 'access': 'vote'});
    await f.doc('trips/t1/members/me').set({
      'access': 'organizer',
      'tastes': ['street-food'],
      'sharingLocation': true,
      'simulated': true,
      'location': const GeoPoint(30.050, 31.260),
    });
    await f.doc('trips/t1/members/bob').set({
      'access': 'vote',
      'tastes': ['bazaars'],
      'sharingLocation': true,
      'location': const GeoPoint(30.046, 31.262),
    });
    for (final (id, place, name, order) in [
      ('s1', 'muizz', 'Al-Muizz Street', 0),
      ('s2', 'azhar', 'Al-Azhar Mosque', 1),
    ]) {
      await f.doc('trips/t1/stops/$id').set({
        'dayIndex': 0,
        'order': order,
        'placeId': place,
        'placeName': name,
        'startTime': '09:00',
        'durationMin': 90,
        'walkMinFromPrev': order == 0 ? null : 12,
        'proposedBy': order == 0 ? 'ai' : 'bob',
        'isFeatured': place == 'azhar',
        'note': 'Go early, before the heat and the crowds, and bring water',
      });
    }
    await f.doc('trips/t1/votes/s1_bob').set({'stopId': 's1', 'uid': 'bob', 'type': 'boost'});
    await f.doc('trips/t1/joinRequests/carol').set({
      'requesterId': 'carol',
      'status': 'pending',
      'tastes': ['street-food', 'bazaars', 'hidden-gems'],
      'matchScore': 0.86,
      'matchReason': 'You both picked street food, bazaars and a slow pace.',
      'message': 'Hi! I am visiting Cairo that week and would love to join.',
      'createdAt': Timestamp.now(),
    });
    // a public plan by someone else, for "Join a trip"
    await f.doc('trips/t2').set({
      'cityId': 'cairo',
      'title': longTitle,
      'organizerId': 'carol',
      'memberIds': ['carol'],
      'status': 'planning',
      'visibility': 'public',
      'dayCount': 2,
      'startDate': start,
      'mergedTastes': ['street-food', 'bazaars', 'sunsets'],
      'joinLimits': {'minAge': 20, 'maxAge': 35, 'maxMembers': 4},
    });
    await f.doc('photos/p1').set({
      'ownerId': 'me',
      'tripId': 't1',
      'storagePath': 'x',
      'url': null,
      'visibility': 'group',
      'tripMemberIds': ['me', 'bob'],
      'hidden': false,
      'reportCount': 0,
      'createdAt': Timestamp.now(),
    });
    return f;
  }

  const routes = [
    '/trips',
    '/trips/new',
    '/trips/join',
    '/trips/public',
    '/trips/t1',
    '/trips/t1/plan',
    '/trips/t1/invite',
    '/trips/t1/requests',
    '/trips/t1/meet',
    '/trips/t1/album',
    '/invite/ABC234',
  ];

  testWidgets('no overflow on a small phone at 1.3× text', (tester) async {
    tester.view.physicalSize = const Size(360 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      EgyptoryApp(
        auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'me')),
        firestore: await seed(),
        cache: MemoryLocalCache(),
        notifications: NoopNotificationService(),
      ),
    );
    await tester.pumpAndSettle();
    // The app starts on Explore (another module). Its layout is checked by its
    // own tests; drop anything it reported so only group-trips screens count.
    tester.takeException();
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));

    final failures = <String>[];
    for (final route in routes) {
      router.go(route);
      await tester.pumpAndSettle();
      final error = tester.takeException();
      if (error != null) failures.add('$route: ${'$error'.split('\n').first}');
      // make sure we really reached the screen (not an error or "Not found" page)
      final location = router.routerDelegate.currentConfiguration.uri.path;
      if (location != route) failures.add('$route: ended on $location');
      if (find.byType(ErrorView).evaluate().isNotEmpty || find.textContaining('No route for').evaluate().isNotEmpty) {
        failures.add('$route: error screen');
      }
    }
    expect(failures, isEmpty);
  });
}
