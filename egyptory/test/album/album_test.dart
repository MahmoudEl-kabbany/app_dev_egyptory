import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/app.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/services/local_cache.dart';
import 'package:egyptory/features/album/logic/album_filter.dart';
import 'package:egyptory/features/notifications/notification_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

TripPhoto photo(String id, String owner, PhotoVisibility v, {int minutesAgo = 0}) => TripPhoto(
      id: id,
      ownerId: owner,
      tripId: 't1',
      storagePath: 'trips/t1/photos/$id.jpg',
      visibility: v,
      createdAt: minutesAgo < 0 ? null : DateTime(2026, 12, 5, 12).subtract(Duration(minutes: minutesAgo)),
    );

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('albumPhotos', () {
    final shared = [photo('g1', 'me', PhotoVisibility.group, minutesAgo: 10), photo('b1', 'bob', PhotoVisibility.everyone, minutesAgo: 5)];
    final mine = [
      photo('g1', 'me', PhotoVisibility.group, minutesAgo: 10),
      photo('p1', 'me', PhotoVisibility.onlyMe, minutesAgo: 1),
      photo('new', 'me', PhotoVisibility.onlyMe, minutesAgo: -1), // still uploading
    ];

    test('All merges both streams once each, newest first', () {
      expect(albumPhotos(AlbumTab.all, shared: shared, mine: mine).map((p) => p.id), ['new', 'p1', 'b1', 'g1']);
    });
    test('Group is the shared photos; Only me is my private ones', () {
      expect(albumPhotos(AlbumTab.group, shared: shared, mine: mine).map((p) => p.id), ['b1', 'g1']);
      expect(albumPhotos(AlbumTab.onlyMe, shared: shared, mine: mine).map((p) => p.id), ['new', 'p1']);
    });
  });

  testWidgets('album: owner changes who can see a photo; others can report it', (tester) async {
    final f = FakeFirebaseFirestore();
    await f.doc('users/alice').set({'displayName': 'Alice', 'role': 'traveler'});
    for (final (u, n) in [('alice', 'Alice'), ('bob', 'Bob')]) {
      await f.doc('publicProfiles/$u').set({'displayName': n, 'role': 'traveler'});
    }
    await f.doc('cities/luxor').set({'nameEn': 'Luxor', 'nameAr': 'الأقصر'});
    await f.doc('trips/t1').set({
      'cityId': 'luxor', 'title': 'Luxor weekend', 'organizerId': 'alice', 'memberIds': ['alice', 'bob'],
      'status': 'planning', 'visibility': 'private', 'dayCount': 1,
      'startDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 1))),
    });
    await f.doc('trips/t1/members/alice').set({'access': 'organizer'});
    await f.doc('trips/t1/members/bob').set({'access': 'vote'});
    Map<String, dynamic> doc(String owner, String vis, int min) => {
          'ownerId': owner, 'tripId': 't1', 'storagePath': 'x', 'url': null, 'visibility': vis,
          'tripMemberIds': ['alice', 'bob'], 'hidden': false, 'reportCount': 0,
          'createdAt': Timestamp.fromDate(DateTime.now().subtract(Duration(minutes: min))),
        };
    await f.doc('photos/a1').set(doc('alice', 'everyone', 3));
    await f.doc('photos/a2').set(doc('alice', 'onlyMe', 2));
    await f.doc('photos/b1').set(doc('bob', 'group', 1));
    await f.doc('photos/b2').set(doc('bob', 'onlyMe', 1)); // Bob's private photo: never shown to Alice

    // a tall phone, so the whole grid is built (it's lazy)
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
    await tester.tap(find.text('Egyptures album'));
    await tester.pumpAndSettle();

    // All: my 2 + Bob's group photo (each tile shows its visibility icon)
    // (the same icons also appear in the legend above the grid)
    Finder inGrid(IconData icon) => find.descendant(of: find.byType(GridView), matching: find.byIcon(icon));
    expect(inGrid(Icons.public), findsOneWidget);
    expect(inGrid(Icons.lock_outline), findsOneWidget);
    expect(inGrid(Icons.groups_2_outlined), findsOneWidget);

    // My public photo → make it Only me
    await tester.tap(inGrid(Icons.public));
    await tester.pumpAndSettle();
    expect(find.text('by Alice'), findsOneWidget);
    await tester.tap(find.text('Who can see?'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('Only me')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('Save')));
    await tester.pumpAndSettle();
    expect((await f.doc('photos/a1').get()).data()!['visibility'], 'onlyMe');

    // Bob's photo → no edit controls, only Report
    await tester.tap(inGrid(Icons.groups_2_outlined));
    await tester.pumpAndSettle();
    expect(find.text('by Bob'), findsOneWidget);
    expect(find.text('Delete photo'), findsNothing);
    await tester.tap(find.text('Report photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spam or unrelated'));
    await tester.pumpAndSettle();
    final reports = await f.collection('reports').get();
    expect(reports.docs.single.data(), containsPair('targetId', 'b1'));
    expect(reports.docs.single.data(), containsPair('reason', 'spam'));
  });
}
