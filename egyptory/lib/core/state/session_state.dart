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
  SessionState({required this._auth, required this._db}) {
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

  void _onAuthChanged(User? fbUser) {
    _userSub?.cancel();
    _firebaseUser = fbUser;
    _user = null;
    if (fbUser == null) {
      _set(SessionStatus.signedOut);
      return;
    }
    _userSub = _db.user(fbUser.uid).snapshots().listen(
      (snap) {
        _user = snap.exists ? snap.data() : null;
        _set(_user == null ? SessionStatus.needsProfile : SessionStatus.ready);
      },
      onError: (Object e) {
        debugPrint('SessionState: profile stream error $e');
        _set(SessionStatus.needsProfile);
      },
    );
  }

  void _set(SessionStatus s) {
    _status = s;
    notifyListeners();
  }

  Future<void> signOut() => _auth.signOut();

  @override
  void dispose() {
    _authSub?.cancel();
    _userSub?.cancel();
    super.dispose();
  }
}
