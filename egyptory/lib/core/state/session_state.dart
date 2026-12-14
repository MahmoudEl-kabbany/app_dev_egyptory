import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../firestore/db.dart';
import '../models/models.dart';

enum SessionStatus {
  /// Firebase hasn't reported yet (app start). Router shows the splash.
  unknown,

  /// No Firebase user.
  signedOut,

  /// Signed in, but `users/{uid}` doesn't exist yet: go to onboarding.
  needsProfile,

  /// Signed in with a profile. [SessionState.user] is non-null.
  ready,
}

/// App-wide session: the signed-in Firebase user and their `users/{uid}`
/// profile, kept live. Proposal: "Provider holds app-wide state: the signed-in
/// user, language and theme."
///
/// It's also the router's `refreshListenable`, so sign-in, sign-out and role
/// changes re-run the redirect automatically.
///
/// ```dart
/// final session = context.watch<SessionState>();
/// session.uid; session.user?.displayName; session.role;
/// ```
///
/// Owner: Mahmoud Magdy (accounts). Everyone reads it.
class SessionState extends ChangeNotifier {
  SessionState({required FirebaseAuth auth, required Db db}) : this._(auth, db);

  SessionState._(this._auth, this._db) {
    _authSub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  final FirebaseAuth _auth;
  final Db _db;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<dynamic>? _userSub;

  SessionStatus _status = SessionStatus.unknown;
  User? _firebaseUser;
  AppUser? _user;

  SessionStatus get status => _status;
  User? get firebaseUser => _firebaseUser;
  AppUser? get user => _user;
  String? get uid => _firebaseUser?.uid;
  UserRole? get role => _user?.role;
  bool get isSignedIn => _firebaseUser != null;
  bool get isPremium => _user?.isPremium ?? false;

  /// A restored account can still have a rejected refresh token, particularly
  /// after switching between the Firebase emulator and the real project.
  Future<bool> canFinishOnboarding(String uid) async {
    final account = _auth.currentUser;
    if (account == null || account.uid != uid) return false;
    try {
      final token = await account.getIdToken(true).timeout(const Duration(seconds: 15));
      return token != null && _auth.currentUser?.uid == uid;
    } on FirebaseAuthException catch (e) {
      if (const {
            'invalid-refresh-token',
            'invalid-user-token',
            'user-token-expired',
            'user-disabled',
            'user-not-found',
            'no-current-user',
          }.contains(e.code) ||
          (e.message?.contains('INVALID_REFRESH_TOKEN') ?? false)) {
        return false;
      }
      rethrow;
    }
  }

  void _onAuthChanged(User? fbUser) {
    _userSub?.cancel();
    _firebaseUser = fbUser;
    _user = null;
    if (fbUser == null) {
      _set(SessionStatus.signedOut);
      return;
    }
    _watchProfile(fbUser.uid);
  }

  void _watchProfile(String accountId) {
    final ref = _db.user(accountId);
    _userSub = ref.snapshots(includeMetadataChanges: true).asyncMap<AppUser?>((snap) {
      if (snap.exists) return snap.data();
      if (snap.metadata.isFromCache) return _user;
      // A document listener can still report a missing local view after the
      // onboarding transaction has already read the committed profile.
      return _db.readCommittedUser(accountId);
    }).listen(
      (profile) {
        if (uid != accountId) return;
        _user = profile;
        _set(_user == null ? SessionStatus.needsProfile : SessionStatus.ready);
      },
      onError: (Object e) {
        if (uid != accountId) return;
        debugPrint('SessionState: profile stream error $e');
        _set(SessionStatus.needsProfile);
      },
    );
  }

  /// An existing profile makes onboarding's transaction a no-op, so there
  /// may be no write event to advance a session that still shows onboarding.
  Future<void> refreshAfterOnboarding(String accountId) async {
    if (uid != accountId || status == SessionStatus.ready) return;
    final profile = await _db.readCommittedUser(accountId);
    if (uid != accountId || status == SessionStatus.ready) return;
    if (profile == null) throw StateError('The saved profile could not be found');
    _userSub?.cancel();
    _user = profile;
    _watchProfile(accountId);
    _set(SessionStatus.ready);
  }

  void _set(SessionStatus s) {
    _status = s;
    notifyListeners();
  }

  final List<Future<void> Function()> _beforeSignOut = [];

  /// Runs [task] at the start of [signOut], while the user is still signed
  /// in (e.g. removing this device's push token from their profile, which
  /// the rules only allow the owner to do). Failures don't block sign-out.
  void addBeforeSignOut(Future<void> Function() task) => _beforeSignOut.add(task);

  Future<void> signOut() async {
    for (final task in _beforeSignOut) {
      try {
        await task().timeout(const Duration(seconds: 5));
      } catch (e) {
        debugPrint('SessionState: before-sign-out task failed: $e');
      }
    }
    await _auth.signOut();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _userSub?.cancel();
    super.dispose();
  }
}
