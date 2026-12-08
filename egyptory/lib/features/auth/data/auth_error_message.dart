import 'package:firebase_auth/firebase_auth.dart';

import '../../../l10n/app_localizations.dart';

String authErrorMessage(AppLocalizations l10n, FirebaseAuthException error) =>
    switch (error.code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => l10n.auth_errInvalidCredentials,
      'invalid-email' => l10n.auth_errInvalidEmail,
      'email-already-in-use' => l10n.auth_errEmailInUse,
      'weak-password' => l10n.auth_errWeakPassword,
      'user-disabled' => l10n.auth_errUserDisabled,
      'too-many-requests' => l10n.auth_errTooManyRequests,
      'network-request-failed' => l10n.auth_errNetwork,
      _ => l10n.auth_errGeneric,
    };
