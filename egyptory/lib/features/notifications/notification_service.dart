import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/state/session_state.dart';
import '../../core/widgets/widgets.dart';
import '../profile/data/profile_repository.dart';

/// CONTRACT, provided by Mahmoud Ashraf (push notifications).
///
/// Pushes are SENT by Cloud Functions (functions/src/index.ts) when plans,
/// votes and join requests change. Every message carries
/// `data: { route: '/trips/abc/requests' }` (an AppRoutes location), and
/// tapping it opens that screen.
///
/// Other modules don't call this directly. If you need a new push, add a
/// Cloud Function trigger and use a `route` from AppRoutes.
abstract class NotificationService {
  /// Called once by app.dart after the router exists.
  Future<void> attach(GoRouter router);
}

/// Does nothing. Used in tests.
class NoopNotificationService implements NotificationService {
  @override
  Future<void> attach(GoRouter router) async {}
}

/// Shows a push that arrived while the app is open as a SnackBar, with an
/// "Open" action when it carries a route. [context] is any context under the
/// app's ScaffoldMessenger (FCM uses `rootNavigatorKey.currentContext`).
/// Kept separate from FCM so it can be widget-tested.
void showPushBanner(BuildContext? context, {String? title, String? body, String? route, required void Function(String) open}) {
  if (context == null || (title == null && body == null)) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final hasRoute = route != null && route.startsWith('/');
  messenger.showSnackBar(SnackBar(
    behavior: SnackBarBehavior.floating,
    duration: const Duration(seconds: 6),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        if (body != null) Text(body),
      ],
    ),
    action: hasRoute ? SnackBarAction(label: context.l10n.notif_open, onPressed: () => open(route)) : null,
  ));
}

/// Opens a push's `route`. Uses `go`, not `push`: a push can arrive while a
/// full-screen page (meeting point map, snap, dev tools) is on top, and
/// pushing a screen from a tab section over it stacks a second copy of the tab
/// layout, which crashes the navigator. `go` lands on the screen with its
/// parents behind it, so Back still works.
void openPushRoute(GoRouter router, String route) {
  if (route.startsWith('/')) router.go(route);
}

/// Firebase Cloud Messaging implementation. Background pushes use the
/// high-importance "trip_updates" Android channel (created in MainActivity.kt,
/// named in AndroidManifest.xml and functions/src/notify.ts).
///
/// Token bookkeeping (users/{uid}.fcmTokens), all run one at a time through
/// [_serial] so a sign-out's deleteToken can't race the next sign-in's
/// getToken (which used to save a soon-dead token on the new account):
///  - signed in / token refresh / app resumed: add this device's token;
///  - sign-out: remove it from the account while still signed in, then
///    delete it on the device so the next account gets a fresh one. Saving
///    is paused until the sign-out lands: deleting the token makes FCM issue
///    a new one, which must not be saved on the account being signed out.
class FcmNotificationService implements NotificationService {
  FcmNotificationService(this._messaging, this._profiles, this._session);

  final FirebaseMessaging _messaging;
  final ProfileRepository _profiles;
  final SessionState _session;
  GoRouter? _router;

  /// The account and token last saved for this device.
  String? _registeredFor;
  String? _token;

  /// True from the start of sign-out until the session reports signed out.
  bool _signingOut = false;

  Future<void> _queue = Future.value();
  // ignore: unused_field
  AppLifecycleListener? _lifecycle;

  Future<void> _serial(Future<void> Function() job) => _queue = _queue.then((_) => job()).catchError((Object e) {
        debugPrint('NotificationService: $e');
      });

  @override
  Future<void> attach(GoRouter router) async {
    _router = router;
    // Listen first: nothing here waits for the permission dialog.
    FirebaseMessaging.onMessageOpenedApp.listen(_open); // app in background, tapped
    // App open: Android shows nothing by itself, so show an in-app banner.
    FirebaseMessaging.onMessage.listen((m) => showPushBanner(
          rootNavigatorKey.currentContext,
          title: m.notification?.title,
          body: m.notification?.body,
          route: m.data['route'] as String?,
          open: (r) {
            if (_router != null) openPushRoute(_router!, r);
          },
        ));
    // Classic FCM registration tokens: Cloud Functions send with
    // admin.messaging().sendEachForMulticast({tokens}). firebase_messaging 17
    // also offers register()/onRegistered (FID); switch once the Admin SDK
    // path for FIDs is confirmed.
    // ignore: deprecated_member_use
    _messaging.onTokenRefresh.listen((_) => _serial(() => _sync(force: true)));
    _session.addListener(() => _serial(_sync));
    _session.addBeforeSignOut(() => _serial(_unregister));
    // Re-save on resume: the server prunes tokens FCM rejects, and this puts
    // a still-valid one back without needing a restart.
    _lifecycle = AppLifecycleListener(onResume: () => _serial(() => _sync(force: true)));
    _serial(_sync); // a token doesn't need the permission on Android
    try {
      // App opened from a terminated state by tapping a notification.
      final initial = await _messaging.getInitialMessage();
      if (initial != null) _open(initial);
      // Android 13+ asks the user; until then pushes arrive but aren't shown.
      await _messaging.requestPermission();
    } catch (e) {
      debugPrint('NotificationService: $e');
    }
  }

  void _open(RemoteMessage m) {
    final route = m.data['route'];
    if (route is String && _router != null) openPushRoute(_router!, route);
  }

  /// Before sign-out: this device stops getting the account's pushes.
  Future<void> _unregister() async {
    _signingOut = true;
    final uid = _registeredFor;
    final token = _token;
    if (uid != null && token != null) {
      try {
        await _profiles.removeFcmToken(uid, token);
      } catch (e) {
        debugPrint('NotificationService: removing the token failed: $e');
      }
    }
    await _deleteDeviceToken();
  }

  Future<void> _deleteDeviceToken() async {
    _registeredFor = null;
    _token = null;
    try {
      // Pairs with getToken() below (classic tokens; see attach()).
      // ignore: deprecated_member_use
      await _messaging.deleteToken();
    } catch (e) {
      debugPrint('NotificationService: deleteToken failed: $e');
    }
  }

  Future<void> _sync({bool force = false}) async {
    final uid = _session.status == SessionStatus.ready ? _session.uid : null;
    if (_session.status == SessionStatus.signedOut) _signingOut = false;
    if (_signingOut) return; // the old account still looks signed in
    if (uid == null) {
      // Signed out without signOut() (e.g. account deleted, session expired):
      // still drop the device token so the next account gets a fresh one.
      // FCM then reports the old token as dead and notifyUsers prunes it.
      if (_session.status == SessionStatus.signedOut && _registeredFor != null) await _deleteDeviceToken();
      return;
    }
    if (!force && _registeredFor == uid) return;
    try {
      // ignore: deprecated_member_use
      final token = await _messaging.getToken();
      if (token == null) return;
      final old = _token;
      await _profiles.addFcmToken(uid, token);
      if (old != null && old != token && _registeredFor == uid) await _profiles.removeFcmToken(uid, old);
      _registeredFor = uid;
      _token = token;
    } catch (e) {
      // e.g. offline at start: the next session change or resume retries.
      debugPrint('NotificationService: token registration failed: $e');
    }
  }
}
