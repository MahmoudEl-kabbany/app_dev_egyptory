import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/app.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/services/local_cache.dart';
import 'package:egyptory/core/widgets/avatars.dart';
import 'package:egyptory/features/notifications/notification_service.dart';
import 'package:egyptory/features/profile/screens/profile_screen.dart';
import 'package:egyptory/features/profile/screens/public_profile_screen.dart';
import 'package:egyptory/features/trips/screens/live_plan_screen.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('Your trips opens member profiles from avatars and the trip from its card', (tester) async {
    const url = 'https://example.test/trip-card-avatar.png';
    final firestore = FakeFirebaseFirestore();
    await firestore.doc('users/u1').set({'displayName': 'Ashraf', 'role': 'traveler'});
    await firestore.doc('publicProfiles/u1').set({'displayName': 'Ashraf'});
    await firestore.doc('publicProfiles/u2').set({'displayName': 'Mahmoud', 'photoUrl': url});
    await firestore.doc('cities/luxor').set({'nameEn': 'Luxor', 'nameAr': 'الأقصر', 'order': 3});
    await firestore.doc('trips/t1').set({
      'cityId': 'luxor',
      'title': 'Luxor with friends',
      'startDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 3))),
      'dayCount': 2,
      'organizerId': 'u1',
      'memberIds': ['u1', 'u2'],
      'status': 'planning',
      'visibility': 'private',
    });

    await tester.pumpWidget(EgyptoryApp(
      auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u1')),
      firestore: firestore,
      cache: MemoryLocalCache(),
      notifications: NoopNotificationService(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trips'));
    await tester.pumpAndSettle();

    expect(find.text('Luxor with friends'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    final picture = find.byWidgetPredicate((widget) => widget is Image && widget.image == const NetworkImage(url));
    expect(picture, findsOneWidget);
    final router = GoRouter.of(tester.element(find.text('Luxor with friends')));
    final otherAvatar = find.byWidgetPredicate((w) => w is InitialsAvatar && w.photoUrl == url);
    await tester.tap(otherAvatar);
    await tester.pumpAndSettle();
    expect(find.byType(PublicProfileScreen), findsOneWidget);
    expect(find.text('Mahmoud'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await Db(firestore).publicProfile('u2').update({'photoUrl': null});
    await tester.pumpAndSettle();
    expect(picture, findsNothing);
    expect(find.text('M'), findsOneWidget);
    await tester.tap(find.text('M'));
    await tester.pumpAndSettle();
    expect(find.byType(PublicProfileScreen), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    await tester.tap(find.text('Trips'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Luxor with friends'));
    await tester.pumpAndSettle();
    expect(find.byType(LivePlanScreen), findsOneWidget);
  });
}
