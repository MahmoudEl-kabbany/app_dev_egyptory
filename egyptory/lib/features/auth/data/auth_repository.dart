import 'package:firebase_auth/firebase_auth.dart';

/// OWNER: Mahmoud Magdy.
/// Firebase Authentication wrapper. Sessions persist automatically on mobile.
///
/// STARTER: email/password works now so every teammate can sign in on day
/// one. TODO(magdy): Google sign-in (optional), password reset, error
/// messages in both languages, role custom claim via the `setRole` function.
class AuthRepository {
  AuthRepository(this._auth);

  final FirebaseAuth _auth;

  Stream<User?> authStateChanges() => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  Future<UserCredential> signUp(String email, String password) =>
      _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);

  Future<void> sendPasswordReset(String email) => _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() => _auth.signOut();
}
