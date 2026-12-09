import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/state/session_state.dart';
import 'package:egyptory/features/profile/data/profile_repository.dart';
import 'package:egyptory/features/profile/screens/settings_screen.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets(
    'premium setting updates the live session without changing role',
    (tester) async {
      final firestore = FakeFirebaseFirestore();
      final db = Db(firestore);
      await firestore.doc('users/owner').set({
        'displayName': 'Owner',
        'role': 'restaurantOwner',
        'isPremium': false,
      });
      final session = SessionState(
        auth: MockFirebaseAuth(
          signedIn: true,
          mockUser: MockUser(uid: 'owner'),
        ),
        db: db,
      );
      addTearDown(session.dispose);
      final repository = ProfileRepository(db);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<SessionState>.value(value: session),
            Provider.value(value: repository),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(session.isPremium, isFalse);
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();

      expect(
        (await firestore.doc('users/owner').get()).get('isPremium'),
        isTrue,
      );
      expect(
        (await firestore.doc('users/owner').get()).get('role'),
        'restaurantOwner',
      );
      expect(session.isPremium, isTrue);
    },
  );
}
