import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// SHARED. Turns any error (Firebase, network, timeout…) into a short,
/// translated message for users. The raw error is still printed to the debug
/// console, so nothing is lost for us.
///
/// ```dart
/// final messenger = ScaffoldMessenger.of(context); // before any await
/// try { ... } catch (e) { showErrorSnackBar(messenger, e); }
/// ```
/// Screens use `ErrorView(error: e)`, which shows the same messages.
enum AppErrorKind { permission, network, notFound, busy, timeout, signIn, generic }

AppErrorKind errorKind(Object? error) {
  if (error is TimeoutException) return AppErrorKind.timeout;
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied' || 'unauthorized':
        return AppErrorKind.permission;
      case 'unavailable' || 'network-request-failed' || 'retry-limit-exceeded':
        return AppErrorKind.network;
      case 'not-found' || 'object-not-found' || 'bucket-not-found':
        return AppErrorKind.notFound;
      case 'resource-exhausted' || 'quota-exceeded' || 'too-many-requests':
        return AppErrorKind.busy;
      case 'deadline-exceeded':
        return AppErrorKind.timeout;
      case 'unauthenticated' || 'user-token-expired' || 'requires-recent-login':
        return AppErrorKind.signIn;
    }
  }
  // dart:io isn't available on every platform, so match by name.
  final type = error.runtimeType.toString();
  if (type == 'SocketException' || type == 'ClientException' || type == 'HandshakeException') {
    return AppErrorKind.network;
  }
  return AppErrorKind.generic;
}

String errorMessage(AppLocalizations l10n, Object? error) => switch (errorKind(error)) {
      AppErrorKind.permission => l10n.common_errorPermission,
      AppErrorKind.network => l10n.common_errorNetwork,
      AppErrorKind.notFound => l10n.common_errorNotFound,
      AppErrorKind.busy => l10n.common_errorBusy,
      AppErrorKind.timeout => l10n.common_errorTimeout,
      AppErrorKind.signIn => l10n.common_errorSignIn,
      AppErrorKind.generic => l10n.common_errorGeneric,
    };

IconData errorIcon(Object? error) => switch (errorKind(error)) {
      AppErrorKind.permission => Icons.lock_outline,
      AppErrorKind.network => Icons.wifi_off_rounded,
      AppErrorKind.notFound => Icons.search_off_rounded,
      AppErrorKind.busy || AppErrorKind.timeout => Icons.hourglass_empty_rounded,
      AppErrorKind.signIn => Icons.login_rounded,
      AppErrorKind.generic => Icons.error_outline_rounded,
    };

/// A floating snack bar with an icon and the friendly message. Grab the
/// messenger before any `await`; it sits under the app's localizations.
void showErrorSnackBar(ScaffoldMessengerState messenger, Object error) {
  debugPrint('Error shown to user: $error');
  final l10n = AppLocalizations.of(messenger.context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.nileNavy,
      content: Row(children: [
        Icon(errorIcon(error), color: AppColors.sunGold),
        const SizedBox(width: 12),
        Expanded(child: Text(errorMessage(l10n, error), style: const TextStyle(color: AppColors.white))),
      ]),
    ));
}
