import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/app_user.dart';
import 'package:egyptory/core/models/enums.dart';
import 'package:egyptory/core/router/routes.dart';
import 'package:egyptory/core/state/session_state.dart';
import 'package:egyptory/core/state/settings_state.dart';
import 'package:egyptory/core/theme/app_theme.dart';
import 'package:egyptory/core/widgets/widgets.dart';
import 'package:egyptory/features/auth/data/auth_repository.dart';
import 'package:egyptory/features/auth/screens/onboarding_screen.dart';
import 'package:egyptory/features/auth/screens/sign_in_screen.dart';
import 'package:egyptory/features/auth/screens/welcome_screen.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/profile/data/profile_repository.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

/// Records what the screens send to [AuthRepository] and can fail on demand.
/// Everything else is the real repository on a mock FirebaseAuth.
class RecordingAuthRepository extends AuthRepository {
  RecordingAuthRepository() : super(MockFirebaseAuth());

  final calls = <String>[];
  FirebaseAuthException? failWith;
  FirebaseAuthException? resetFailWith;

  @override
  Future<UserCredential> signIn(String email, String password) {
    calls.add('signIn($email|$password)');
    if (failWith != null) return Future.error(failWith!);
    return super.signIn(email, password);
  }

  @override
  Future<UserCredential> signUp(String email, String password) {
    calls.add('signUp($email|$password)');
    if (failWith != null) return Future.error(failWith!);
    return super.signUp(email, password);
  }

  @override
  Future<void> sendPasswordReset(String email) {
    calls.add('sendPasswordReset($email)');
    if (resetFailWith != null) return Future.error(resetFailWith!);
    return Future.value();
  }
}

class _FlakyProfileRepository extends ProfileRepository {
  _FlakyProfileRepository(super.db);
  int calls = 0;

  @override
  Future<bool> saveProfile(AppUser user, {AppUser? original}) async {
    if (++calls == 1) throw StateError('connection interrupted');
    return super.saveProfile(user, original: original);
  }
}

/// The listener sees an empty local view while transactions see the server.
class _StaleProfileDb extends Db {
  _StaleProfileDb(this.server) : super(FakeFirebaseFirestore());

  final Db server;

  @override
  Future<AppUser?> readCommittedUser(String uid) => server.readCommittedUser(uid);
}

class _FailingSignOutSession extends SessionState {
  _FailingSignOutSession() : super(auth: MockFirebaseAuth(), db: Db(FakeFirebaseFirestore()));

  @override
  Future<void> signOut() => Future.error(FirebaseAuthException(code: 'network-request-failed'));
}

/// Screens tests for the restyled auth flow. The point of the restyle is that
/// logic did not change, so these pin what each screen sends to the repositories.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  /// Pumps [home] at `/start` inside a router that records navigation.
  Future<List<String>> pump(
    WidgetTester tester,
    Widget home, {
    List<SingleChildWidget>? extra,
    String start = '/start',
  }) async {
    phone(tester);
    final visited = <String>[];
    Widget marker(String name, GoRouterState s) {
      visited.add(s.uri.toString());
      return Text('at $name');
    }

    final router = GoRouter(
      initialLocation: start,
      routes: [
        GoRoute(path: '/start', builder: (_, _) => home),
        GoRoute(path: AppRoutes.welcome, builder: (_, s) => marker('welcome', s)),
        GoRoute(path: AppRoutes.signIn, builder: (_, s) => marker('signIn', s)),
        GoRoute(path: AppRoutes.signUp, builder: (_, s) => marker('signUp', s)),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsState>(create: (_) => SettingsState()),
          ...?extra,
        ],
        child: MaterialApp.router(
          routerConfig: router,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          locale: const Locale('en'),
          theme: AppTheme.light('en'),
        ),
      ),
    );
    await tester.pump();
    return visited;
  }

  Finder field(int i) => find.byType(TextFormField).at(i);

  group('welcome', () {
    testWidgets('shows the copy and sends both buttons to sign-up / sign-in, keeping ?from=', (tester) async {
      final visited = await pump(
        tester,
        const WelcomeScreen(),
        start: '/start?from=${Uri.encodeComponent('/invite/ABC')}',
      );
      expect(find.text('EVERY STONE\nHAS A STORY.'), findsOneWidget);
      expect(find.text('Create account'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('EN'), findsNothing); // English-only: no language toggle

      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      expect(visited.last, '${AppRoutes.signUp}?from=%2Finvite%2FABC');
    });

    testWidgets('Sign in goes to /sign-in', (tester) async {
      final visited = await pump(tester, const WelcomeScreen());
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(visited.last, AppRoutes.signIn);
    });

    testWidgets('onboarding sign-out failures use the shared friendly error', (tester) async {
      final session = _FailingSignOutSession();
      addTearDown(session.dispose);
      await pump(tester, const OnboardingScreen(), extra: [ChangeNotifierProvider<SessionState>.value(value: session)]);

      await tester.tap(find.text('Sign out'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  group('sign in', () {
    late RecordingAuthRepository repo;
    setUp(() => repo = RecordingAuthRepository());

    Future<void> open(WidgetTester tester, {bool signUp = false, String start = '/start'}) => pump(
      tester,
      SignInScreen(isSignUp: signUp),
      extra: [Provider<AuthRepository>.value(value: repo)],
      start: start,
    );

    testWidgets('empty form still goes straight to the repository, as before', (tester) async {
      await open(tester);
      await tester.tap(find.text('Sign in').last);
      await tester.pump();
      expect(repo.calls, ['signIn(|)']);
    });

    testWidgets('an invalid entry is passed through unchanged', (tester) async {
      await open(tester);
      await tester.enterText(field(0), 'not-an-email');
      await tester.enterText(field(1), 'x');
      await tester.tap(find.text('Sign in').last);
      await tester.pump();
      expect(repo.calls, ['signIn(not-an-email|x)']);
    });

    testWidgets('a Firebase error is shown on the password field, button recovers', (tester) async {
      repo.failWith = FirebaseAuthException(code: 'wrong-password', message: 'The password is wrong.');
      await open(tester);
      await tester.enterText(field(0), 'a@b.c');
      await tester.enterText(field(1), 'nope');
      await tester.tap(find.text('Sign in').last);
      await tester.pump();
      await tester.pump();
      expect(find.text("That email and password don't match."), findsOneWidget);
      expect(find.text('The password is wrong.'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('forgot password requires an email and sends the trimmed address', (tester) async {
      await open(tester);
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      expect(find.text('Enter your email address first.'), findsOneWidget);
      expect(repo.calls, isEmpty);

      await tester.enterText(field(0), '  traveler@example.com  ');
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      expect(repo.calls, ['sendPasswordReset(traveler@example.com)']);
      expect(find.text('If an account exists for that email, a password reset link is on its way.'), findsOneWidget);
    });

    testWidgets('forgot password maps auth failures without showing raw details', (tester) async {
      repo.resetFailWith = FirebaseAuthException(code: 'user-not-found', message: 'raw firebase detail');
      await open(tester);
      await tester.enterText(field(0), 'traveler@example.com');
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      expect(find.text('raw firebase detail'), findsNothing);
      expect(find.text('If an account exists for that email, a password reset link is on its way.'), findsOneWidget);
    });

    testWidgets('success calls signIn with the typed values', (tester) async {
      await open(tester);
      await tester.enterText(field(0), 'a@b.c');
      await tester.enterText(field(1), 'secret12');
      await tester.tap(find.text('Sign in').last);
      await tester.pumpAndSettle();
      expect(repo.calls, ['signIn(a@b.c|secret12)']);
    });

    testWidgets('submitting from the keyboard on the password field also signs in', (tester) async {
      await open(tester);
      await tester.enterText(field(1), 'secret12');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(repo.calls, ['signIn(|secret12)']);
    });

    testWidgets('the footer link keeps ?from=', (tester) async {
      final from = Uri.encodeComponent('/invite/ABC');
      final visited = await pump(
        tester,
        const SignInScreen(),
        extra: [Provider<AuthRepository>.value(value: repo)],
        start: '/start?from=$from',
      );
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      expect(visited.last, '${AppRoutes.signUp}?from=%2Finvite%2FABC');
    });

    testWidgets('the back button returns to welcome, keeping ?from=', (tester) async {
      final visited = await pump(
        tester,
        const SignInScreen(),
        extra: [Provider<AuthRepository>.value(value: repo)],
        start: '/start?from=${Uri.encodeComponent('/invite/ABC')}',
      );
      await tester.tap(find.byType(BackCircleButton));
      await tester.pumpAndSettle();
      expect(visited.last, '${AppRoutes.welcome}?from=%2Finvite%2FABC');
    });

    testWidgets('no language toggle, and Show reveals the password', (tester) async {
      await open(tester);
      expect(find.text('EN'), findsNothing);
      expect(find.text('Show'), findsOneWidget);
      await tester.tap(find.text('Show'));
      await tester.pump();
      expect(find.text('Hide'), findsOneWidget);
    });

    group('sign up', () {
      testWidgets('has email, password and confirm password', (tester) async {
        await open(tester, signUp: true);
        expect(find.text('START YOUR STORY.'), findsOneWidget);
        expect(find.byType(TextFormField), findsNWidgets(3));
      });

      testWidgets('empty form reaches signUp (no new rules), mismatch does not', (tester) async {
        await open(tester, signUp: true);
        await tester.tap(find.text('Create account').first);
        await tester.pump();
        expect(repo.calls, ['signUp(|)']);

        repo.calls.clear();
        await tester.enterText(field(1), 'secret12');
        await tester.enterText(field(2), 'different');
        await tester.tap(find.text('Create account').first);
        await tester.pump();
        expect(find.text("Passwords don't match"), findsOneWidget);
        expect(repo.calls, isEmpty);
      });

      testWidgets('success calls signUp with the typed values', (tester) async {
        await open(tester, signUp: true);
        await tester.enterText(field(0), 'a@b.c');
        await tester.enterText(field(1), 'secret12');
        await tester.enterText(field(2), 'secret12');
        await tester.tap(find.text('Create account').first);
        await tester.pumpAndSettle();
        expect(repo.calls, ['signUp(a@b.c|secret12)']);
      });

      testWidgets('a Firebase error shows on the password field', (tester) async {
        repo.failWith = FirebaseAuthException(code: 'weak-password', message: 'Password is too weak.');
        await open(tester, signUp: true);
        await tester.enterText(field(1), '1');
        await tester.enterText(field(2), '1');
        await tester.tap(find.text('Create account').first);
        await tester.pump();
        await tester.pump();
        expect(find.text('Choose a stronger password and try again.'), findsOneWidget);
        expect(find.text('Password is too weak.'), findsNothing);
      });
    });
  });

  group('onboarding', () {
    late FakeFirebaseFirestore firestore;
    late MockFirebaseAuth auth;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      auth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'u1', email: 'a@b.c'),
      );
    });

    Future<void> open(WidgetTester tester, {ProfileRepository? profiles, Db? sessionDb}) async {
      final db = Db(firestore);
      final session = SessionState(auth: auth, db: sessionDb ?? db);
      addTearDown(session.dispose);
      await pump(
        tester,
        const OnboardingScreen(),
        extra: [
          ChangeNotifierProvider<SessionState>.value(value: session),
          Provider<ProfileRepository>.value(value: profiles ?? ProfileRepository(db)),
          Provider<PlacesRepository>.value(value: PlacesRepository(db)),
        ],
      );
      await tester.pump();
      await tester.pump();
    }

    for (final action in ['Finish', 'Skip optional details']) {
      testWidgets('$action resumes the committed profile when the listener still sees it missing', (tester) async {
        final server = Db(firestore);
        await open(tester, sessionDb: _StaleProfileDb(server));
        final session = tester.element(find.byType(OnboardingScreen)).read<SessionState>();
        await tester.enterText(field(0), 'New draft');
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
        await ProfileRepository(server)
            .saveProfile(const AppUser(uid: 'u1', displayName: 'Saved name', role: UserRole.restaurantOwner));
        expect(session.status, SessionStatus.needsProfile);
        await tester.ensureVisible(find.text(action));
        await tester.tap(find.text(action));
        await tester.pumpAndSettle();
        expect(session.status, SessionStatus.ready);
        expect(session.user!.displayName, 'Saved name');
        expect(session.role, UserRole.restaurantOwner);
      });
    }

    testWidgets('a restored account loads its existing profile despite a missing listener snapshot', (tester) async {
      final server = Db(firestore);
      await ProfileRepository(server).saveProfile(const AppUser(uid: 'u1', displayName: 'Saved name'));
      await open(tester, sessionDb: _StaleProfileDb(server));
      await tester.pumpAndSettle();
      final session = tester.element(find.byType(OnboardingScreen)).read<SessionState>();
      expect(session.status, SessionStatus.ready);
      expect(session.user!.displayName, 'Saved name');
    });

    testWidgets('shows the name field and both role cards, Traveler selected', (tester) async {
      await open(tester);
      expect(find.text('SET UP YOUR\nPROFILE.'), findsOneWidget);
      expect(find.text('Traveler'), findsOneWidget);
      expect(find.text('Restaurant owner'), findsOneWidget);
      expect(find.text('EN'), findsNothing);
    });

    testWidgets('an empty name saves nothing (same guard as before)', (tester) async {
      await open(tester);
      await tester.enterText(field(0), '   ');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Enter your name to continue.'), findsOneWidget);
      expect((await firestore.doc('users/u1').get()).exists, isFalse);
    });

    testWidgets('success saves the name and the Traveler role through ProfileRepository', (tester) async {
      await open(tester);
      await tester.enterText(find.byType(TextFormField), '  Rana  ');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect((await firestore.doc('users/u1').get()).exists, isFalse);
      await tester.enterText(field(0), '1998');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('  Rana  '), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('1998'), findsOneWidget);
      await tester.ensureVisible(find.text('Skip optional details'));
      await tester.tap(find.text('Skip optional details'));
      await tester.pumpAndSettle();
      final user = (await firestore.doc('users/u1').get()).data()!;
      expect(user['birthYear'], isNull);
      expect(user['displayName'], 'Rana');
      expect(user['role'], UserRole.traveler.name);
      expect((await firestore.doc('publicProfiles/u1').get()).exists, isTrue);
    });

    testWidgets('picking Restaurant owner saves that role', (tester) async {
      await open(tester);
      await tester.enterText(find.byType(TextFormField), 'Nile Terrace');
      await tester.tap(find.text('Restaurant owner'));
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.enterText(field(0), '1990');
      await tester.ensureVisible(find.text('Finish'));
      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();
      expect((await firestore.doc('users/u1').get()).data()!['birthYear'], 1990);
      expect((await firestore.doc('users/u1').get()).data()!['role'], UserRole.restaurantOwner.name);
    });

    testWidgets('failed Finish keeps input and Retry saves the same draft', (tester) async {
      final profiles = _FlakyProfileRepository(Db(firestore));
      await open(tester, profiles: profiles);
      await tester.enterText(field(0), 'Mona');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(profiles.calls, 0);
      await tester.enterText(field(0), '2999');
      await tester.ensureVisible(find.text('Finish'));
      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();
      expect(find.textContaining('four-digit year'), findsOneWidget);
      expect(profiles.calls, 0);
      await tester.enterText(field(0), '1995');
      await tester.ensureVisible(find.text('Finish'));
      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();
      expect(profiles.calls, 1);
      expect(tester.widget<TextFormField>(field(0)).controller!.text, '1995');
      expect(find.byType(SnackBar), findsOneWidget);
      await tester.ensureVisible(find.text('Retry'));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(profiles.calls, 2);
      expect((await firestore.doc('users/u1').get())['birthYear'], 1995);
    });
  });
}
