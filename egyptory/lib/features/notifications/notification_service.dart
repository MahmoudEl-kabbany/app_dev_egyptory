import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/session_state.dart';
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

/// Firebase Cloud Messaging implementation.
/// TODO(ashraf): foreground banner (onMessage) styled like the app,
/// Android notification channel, Cloud Functions that send the pushes.
class FcmNotificationService implements NotificationService {
  FcmNotificationService(this._messaging, this._profiles, this._session);

  final FirebaseMessaging _messaging;
  final ProfileRepository _profiles;
  final SessionState _session;
  GoRouter? _router;
  String? _registeredFor;

  @override
  Future<void> attach(GoRouter router) async {
    _router = router;
    try {
      await _messaging.requestPermission();
      // App opened from a terminated state by tapping a notification.
      final initial = await _messaging.getInitialMessage();
      if (initial != null) _open(initial);
      // App in background, notification tapped.
      FirebaseMessaging.onMessageOpenedApp.listen(_open);
      FirebaseMessaging.onMessage.listen((m) => debugPrint('Push (foreground): ${m.notification?.title}'));
      // Classic FCM registration tokens: Cloud Functions send with
      // admin.messaging().sendEachForMulticast({tokens}). firebase_messaging 17
      // also offers register()/onRegistered (FID); switch once the Admin SDK
      // path for FIDs is confirmed.
      // ignore: deprecated_member_use
      _messaging.onTokenRefresh.listen((_) => _registerToken(force: true));
      _session.addListener(_registerToken);
      _registerToken();
    } catch (e) {
      debugPrint('NotificationService: $e');
    }
  }

  void _open(RemoteMessage m) {
    final route = m.data['route'];
    if (route is String && route.startsWith('/')) _router?.push(route);
  }

  Future<void> _registerToken({bool force = false}) async {
    final uid = _session.status == SessionStatus.ready ? _session.uid : null;
    if (uid == null || (!force && _registeredFor == uid)) return;
    _registeredFor = uid;
    // ignore: deprecated_member_use
    final token = await _messaging.getToken();
    if (token != null) await _profiles.addFcmToken(uid, token);
  }
}
