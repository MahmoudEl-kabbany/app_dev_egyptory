import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/app.dart';
import 'package:egyptory/core/services/local_cache.dart';
import 'package:egyptory/features/notifications/notification_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('Your trips lists a trip the user belongs to', (tester) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.doc('users/u1').set({'displayName': 'Ashraf', 'role': 'traveler'});
    await firestore.doc('cities/luxor').set({'nameEn': 'Luxor', 'nameAr': 'الأقصر', 'order': 3});
    await firestore.doc('trips/t1').set({
      'cityId': 'luxor',
      'title': 'Luxor with friends',
      'startDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 3))),
      'dayCount': 2,
      'organizerId': 'u1',
      'memberIds': ['u1'],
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
  });
}
