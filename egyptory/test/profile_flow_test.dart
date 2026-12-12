import 'package:egyptory/app.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/router/routes.dart';
import 'package:egyptory/core/services/local_cache.dart';
import 'package:egyptory/core/state/session_state.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/notifications/notification_service.dart';
import 'package:egyptory/features/profile/data/profile_codes.dart';
import 'package:egyptory/features/profile/data/profile_repository.dart';
import 'package:egyptory/features/profile/screens/blocked_users_screen.dart';
import 'package:egyptory/features/profile/screens/public_profile_screen.dart';
import 'package:egyptory/features/profile/widgets/profile_card.dart';
import 'package:egyptory/features/reviews/data/review_repository.dart';
import 'package:egyptory/features/safety/data/safety_repository.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

// The auth mock inherits mutable fields from MockUser.
// ignore: must_be_immutable
class _ExpiredUser extends MockUser {
  _ExpiredUser() : super(uid: 'expired-account');

  @override
  Future<String> getIdToken([bool forceRefresh = false]) {
    if (!forceRefresh) return super.getIdToken();
    throw FirebaseAuthException(code: 'unknown', message: 'An internal error has occurred. [ INVALID_REFRESH_TOKEN ]');
  }
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('countryName converts ISO codes and preserves unknown legacy values', () {
    expect(countryName('FR'), 'France');
    expect(countryName('fr'), 'France');
    expect(countryName('ZZ'), 'ZZ');
  });

  testWidgets('Finish offers sign-in when Firebase rejects the restored session', (tester) async {
    final firestore = FakeFirebaseFirestore();
    final auth = MockFirebaseAuth(signedIn: true, mockUser: _ExpiredUser());
    await tester.pumpWidget(
      EgyptoryApp(
        auth: auth,
        firestore: firestore,
        cache: MemoryLocalCache(),
        notifications: NoopNotificationService(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Salma');
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Finish'));
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Your session expired'), findsOneWidget);
    expect((await firestore.doc('users/expired-account').get()).exists, isFalse);
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(auth.currentUser, isNull);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('a viewer sees home city appear and disappear on another profile card', (tester) async {
    final db = Db(FakeFirebaseFirestore());
    final repo = ProfileRepository(db);
    await db.raw.doc('cities/cairo').set({'nameEn': 'Cairo'});
    const profile = AppUser(uid: 'other-traveler', displayName: 'Salma', homeCityId: 'cairo');
    await repo.saveProfile(profile);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider.value(value: repo),
          Provider.value(value: PlacesRepository(db)),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(body: ProfileCard(uid: 'other-traveler')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cairo'), findsOneWidget);
    await repo.saveProfile(profile.copyWith(visibility: const ProfileVisibility(homeCity: false)), original: profile);
    await tester.pumpAndSettle();
    expect(find.text('Cairo'), findsNothing);
    expect(find.text('Salma'), findsOneWidget);
    expect((await db.user('other-traveler').get()).data()!.homeCityId, 'cairo');
  });

  testWidgets('public profile shows shared fields, stats, recent reviews, and safety actions', (tester) async {
    final firestore = FakeFirebaseFirestore();
    final db = Db(firestore);
    final profiles = ProfileRepository(db);
    const profile = AppUser(
      uid: 'traveler',
      displayName: 'Salma',
      email: 'private@example.com',
      gender: Gender.female,
      birthYear: 1998,
      nationality: 'EG',
      languages: ['ar'],
      visibility: ProfileVisibility(age: true, nationality: true, languages: true),
    );
    await profiles.saveProfile(profile);
    await firestore.doc('publicProfiles/traveler').update({
      'plansJoined': 6,
      'citiesExplored': 2,
      'tripMateRating': {'avg': 4.8, 'count': 2},
    });
    await db.reviews
        .doc('mate-review')
        .set(
          const Review(
            id: 'mate-review',
            targetType: ReviewTargetType.tripMate,
            targetId: 'traveler',
            authorId: 'reviewer',
            authorName: 'Omar',
            rating: 5,
            text: 'Kind and on time.',
          ),
        );
    final session = SessionState(
      auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'viewer')),
      db: db,
    );
    addTearDown(session.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SessionState>.value(value: session),
          Provider.value(value: profiles),
          Provider.value(value: ReviewRepository(db)),
          Provider.value(value: SafetyRepository(db)),
          Provider.value(value: PlacesRepository(db)),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: PublicProfileScreen(uid: 'traveler'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Salma'), findsOneWidget);
    expect(find.text('Female'), findsNothing);
    expect(find.text('Egypt'), findsOneWidget);
    expect(find.text('Arabic'), findsOneWidget);
    expect(find.text('${DateTime.now().year - 1998}'), findsOneWidget);
    expect(find.text('4.8'), findsOneWidget);
    expect(find.text('Omar'), findsOneWidget);
    expect(find.text('Kind and on time.'), findsOneWidget);
    expect(find.text('private@example.com'), findsNothing);
    expect(find.text('Male'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Block'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Block'));
    await tester.pumpAndSettle();
    expect((await firestore.doc('blocks/viewer_traveler').get()).exists, isTrue);
    expect(find.widgetWithText(OutlinedButton, 'Unblock'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Report'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spam or unrelated'));
    await tester.pumpAndSettle();
    expect((await firestore.doc('reports/viewer_traveler').get()).get('targetType'), 'user');

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SessionState>.value(value: session),
          Provider.value(value: profiles),
          Provider.value(value: ReviewRepository(db)),
          Provider.value(value: SafetyRepository(db)),
          Provider.value(value: PlacesRepository(db)),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: BlockedUsersScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Salma'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Unblock'));
    await tester.pumpAndSettle();
    expect((await firestore.doc('blocks/viewer_traveler').get()).exists, isFalse);
  });

  for (final role in UserRole.values) {
    testWidgets('${role.name} completes onboarding and opens both editors from the profile tab', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      final firestore = FakeFirebaseFirestore();
      final repo = ProfileRepository(Db(firestore));
      final owner = role == UserRole.restaurantOwner;
      await firestore.doc('cities/cairo').set({'nameEn': 'Cairo', 'order': 1});
      Widget app() => EgyptoryApp(
        auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'test-account')),
        firestore: firestore,
        cache: MemoryLocalCache(),
        notifications: NoopNotificationService(),
      );
      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      String path() =>
          GoRouter.of(tester.element(find.byType(NavigationBar).first)).routerDelegate.currentConfiguration.uri.path;
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), owner ? 'Nile Terrace' : 'Salma');
      if (owner) await tap(find.text('Restaurant owner'));
      await tap(find.text('Continue'));
      if (owner) {
        await tester.enterText(find.byType(TextFormField), '1997');
        await tap(find.widgetWithText(ListTile, 'Nationality').first);
        await tester.enterText(find.byType(TextFormField).last, 'Egypt');
        await tester.pumpAndSettle();
        await tap(find.text('Egypt').last);
        await tap(find.byTooltip('Add a language'));
        await tester.enterText(find.byType(TextFormField).last, 'Arabic');
        await tester.pumpAndSettle();
        await tap(find.text('Arabic').last);
        await tap(find.widgetWithText(ListTile, 'Home city').first);
        await tap(find.text('Cairo'));
        await tap(find.text('Finish'));
      } else {
        await tap(find.text('Skip optional details'));
      }
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect((await firestore.doc('users/test-account').get()).exists, isTrue);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(path(), owner ? AppRoutes.ownerListing : AppRoutes.explore);

      // Recreate the entire app with the same account and persisted documents.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      final profilePath = owner ? AppRoutes.ownerProfile : AppRoutes.profile;
      await tap(find.text('Profile'));
      expect(path(), profilePath);
      await tap(find.text('Edit profile'));
      expect(find.text(owner ? 'Nile Terrace' : 'Salma'), findsOneWidget);
      final edit = GoRouterState.of(tester.element(find.byType(TextFormField).first));
      expect(edit.matchedLocation, owner ? AppRoutes.ownerProfileEdit : AppRoutes.profileEdit);
      await tester.enterText(find.byType(TextFormField).first, 'Unsaved');
      await tap(find.text('Cancel'));
      expect(path(), profilePath);
      expect((await firestore.doc('users/test-account').get())['displayName'], owner ? 'Nile Terrace' : 'Salma');
      if (owner) expect(find.text('Cairo'), findsOneWidget);
      if (owner) {
        final visible = (await repo.getPublicProfile('test-account'))!;
        expect(visible.nationality, 'EG');
        expect(visible.languages, ['ar']);
      }
      await tap(find.text('Profile privacy'));
      final privacy = GoRouterState.of(tester.element(find.byType(SwitchListTile).first));
      expect(privacy.matchedLocation, owner ? AppRoutes.ownerProfilePrivacy : AppRoutes.profilePrivacy);
      expect(find.byType(SwitchListTile), findsNWidgets(5));
      await tap(find.widgetWithText(SwitchListTile, 'Home city'));
      await tap(find.text('Save'));
      expect(path(), profilePath);
      expect(find.text('Cairo'), findsNothing);
      expect((await repo.getPublicProfile('test-account'))!.homeCityId, isNull);
      if (owner) {
        expect((await firestore.doc('users/test-account').get())['homeCityId'], 'cairo');
      }
    });
  }
}
