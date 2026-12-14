import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/app.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/services/local_cache.dart';
import 'package:egyptory/core/widgets/avatars.dart';
import 'package:egyptory/features/notifications/notification_service.dart';
import 'package:egyptory/features/profile/screens/profile_screen.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('shared members show distance, and AI fair point picks the nearest place', (tester) async {
    final f = FakeFirebaseFirestore();
    await f.doc('users/alice').set({'displayName': 'Alice', 'role': 'traveler'});
    for (final (u, n) in [('alice', 'Alice'), ('bob', 'Bob')]) {
      await f.doc('publicProfiles/$u').set({'displayName': n, 'role': 'traveler'});
    }
    await f.doc('cities/luxor').set({'nameEn': 'Luxor', 'nameAr': 'الأقصر', 'center': const GeoPoint(25.70, 32.64)});
    await f.doc('places/karnak').set({'cityId': 'luxor', 'nameEn': 'Karnak Temple', 'nameAr': 'الكرنك', 'location': const GeoPoint(25.7188, 32.6573)});
    await f.doc('places/temple').set({'cityId': 'luxor', 'nameEn': 'Luxor Temple', 'nameAr': 'معبد الأقصر', 'location': const GeoPoint(25.6995, 32.6390)});
    await f.doc('trips/t1').set({
      'cityId': 'luxor', 'title': 'Luxor weekend', 'organizerId': 'alice', 'memberIds': ['alice', 'bob'],
      'status': 'planning', 'visibility': 'private', 'dayCount': 1,
      'startDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 1))),
    });
    // Both near Karnak, sharing (simulated) positions.
    await f.doc('trips/t1/members/alice').set({
      'access': 'organizer', 'sharingLocation': true, 'simulated': true, 'location': const GeoPoint(25.7195, 32.6560),
    });
    await f.doc('trips/t1/members/bob').set({
      'access': 'vote', 'sharingLocation': true, 'simulated': true, 'location': const GeoPoint(25.7180, 32.6590),
    });

    // a tall phone, so the member list below the map is fully visible
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(EgyptoryApp(
      auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'alice')),
      firestore: f,
      cache: MemoryLocalCache(),
      notifications: NoopNotificationService(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trips'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Luxor weekend'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meeting point'));
    await tester.pumpAndSettle();

    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('Sharing location: on'), findsOneWidget);

    await tester.tap(find.text('AI fair point'));
    await tester.pumpAndSettle();

    final point = (await f.doc('trips/t1').get()).data()!['meetingPoint'] as Map<String, dynamic>;
    expect(point['placeId'], 'karnak');
    expect(point['label'], 'Karnak Temple');
    expect(point['setBy'], 'alice');
    // with a meeting point, each sharing member shows distance + walk time
    expect(find.textContaining(RegExp(r'\d+ m · \d+ min')), findsNWidgets(2));

    const photoUrl = 'https://example.test/meeting-point-member.png';
    await Db(f).publicProfile('bob').update({'photoUrl': photoUrl});
    await tester.pumpAndSettle();
    final bobAvatars = find.byWidgetPredicate((w) => w is InitialsAvatar && w.photoUrl == photoUrl);
    expect(bobAvatars, findsNWidgets(2));
    await tester.tap(find.byWidgetPredicate((w) => w is InitialsAvatar && w.photoUrl == photoUrl && w.size == 40));
    await tester.pumpAndSettle();
    expect(find.text('Traveler profile'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(bobAvatars, findsNWidgets(2));
    await tester.tap(find.byWidgetPredicate((w) => w is InitialsAvatar && w.text == 'A' && w.size == 40));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
  });
}
