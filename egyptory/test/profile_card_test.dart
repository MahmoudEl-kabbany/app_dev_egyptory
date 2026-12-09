import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/state/session_state.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/profile/data/profile_repository.dart';
import 'package:egyptory/features/profile/widgets/profile_card.dart';
import 'package:egyptory/features/safety/data/safety_repository.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('shows only public stats and offers other-user safety actions', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    final db = Db(firestore);
    final profiles = ProfileRepository(db);
    const user = AppUser(
      uid: 'other',
      displayName: 'Salma',
      email: 'private@example.com',
      birthYear: 1998,
      nationality: 'EG',
      visibility: ProfileVisibility(
        age: false,
        nationality: false,
        languages: false,
        homeCity: false,
      ),
    );
    await profiles.saveProfile(user);
    await firestore.doc('publicProfiles/other').update({
      'plansJoined': 6,
      'citiesExplored': 2,
      'tripMateRating': {'avg': 4.8, 'count': 3},
    });
    final session = SessionState(
      auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'viewer')),
      db: db,
    );
    addTearDown(session.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SessionState>.value(value: session),
          Provider.value(value: db),
          Provider.value(value: profiles),
          Provider.value(value: PlacesRepository(db)),
          Provider.value(value: SafetyRepository(db)),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: ProfileCard(uid: 'other', trailing: Text('86%')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Salma'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('86%'), findsOneWidget);
    expect(find.text('private@example.com'), findsNothing);
    expect(find.text('${DateTime.now().year - 1998}'), findsNothing);
    expect(find.byTooltip('Profile safety actions'), findsOneWidget);
    final public = (await firestore.doc('publicProfiles/other').get()).data()!;
    expect(public.containsKey('email'), isFalse);

    await tester.tap(find.byTooltip('Profile safety actions'));
    await tester.pumpAndSettle();
    expect(find.text('Block'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Block'));
    await tester.pumpAndSettle();
    expect((await firestore.doc('blocks/viewer_other').get()).exists, isTrue);
  });

  testWidgets(
    'self cards keep their optional trailing and have no safety menu',
    (tester) async {
      final db = Db(FakeFirebaseFirestore());
      final profiles = ProfileRepository(db);
      await profiles.saveProfile(const AppUser(uid: 'self', displayName: 'Me'));
      final session = SessionState(
        auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'self')),
        db: db,
      );
      addTearDown(session.dispose);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<SessionState>.value(value: session),
            Provider.value(value: profiles),
            Provider.value(value: PlacesRepository(db)),
            Provider.value(value: SafetyRepository(db)),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: ProfileCard(uid: 'self', trailing: Text('Self')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Self'), findsOneWidget);
      expect(find.byTooltip('Profile safety actions'), findsNothing);
      expect(find.byIcon(Icons.more_vert), findsNothing);
    },
  );
}
