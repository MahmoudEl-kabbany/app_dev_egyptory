import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/firestore/db.dart';
import 'core/router/app_router.dart';
import 'core/services/gemini_client.dart';
import 'core/services/local_cache.dart';
import 'core/services/location_service.dart';
import 'core/services/osrm_service.dart';
import 'core/state/session_state.dart';
import 'core/state/settings_state.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_providers.dart';
import 'features/explore/explore_providers.dart';
import 'features/notifications/notification_service.dart';
import 'features/profile/data/profile_repository.dart';
import 'features/trips/trips_providers.dart';
import 'l10n/app_localizations.dart';

/// Root widget. Builds the provider tree and the router.
///
/// Dependencies are passed in (not grabbed from `.instance`) so tests can use
/// fakes: see test/widget_test.dart.
///
/// You rarely need to edit this file. Add providers to your module's list
/// instead: `accountsModuleProviders` (Magdy), `tripsModuleProviders`
/// (Ashraf), `exploreModuleProviders` (Rana).
class EgyptoryApp extends StatelessWidget {
  const EgyptoryApp({
    super.key,
    required this.auth,
    required this.firestore,
    required this.cache,
    this.storage,
    this.notifications,
  });

  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final LocalCache cache;

  /// Null → FirebaseStorage.instance (created lazily on first use).
  final FirebaseStorage? storage;

  /// Null → real FCM implementation.
  final NotificationService? notifications;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ---- Core (shared) ----------------------------------------------------
        Provider<FirebaseAuth>.value(value: auth),
        Provider<Db>(create: (_) => Db(firestore)),
        Provider<LocalCache>.value(value: cache),
        Provider<FirebaseStorage>(create: (_) => storage ?? FirebaseStorage.instance),
        ChangeNotifierProvider<SettingsState>(create: (_) => SettingsState(cache)),
        ChangeNotifierProvider<SessionState>(create: (c) => SessionState(auth: auth, db: c.read<Db>())),
        ChangeNotifierProvider<LocationService>(create: (_) => LocationService(simulated: AppConfig.demoLocation)),
        Provider<OsrmService>(create: (_) => OsrmService()),
        Provider<GeminiClient>(create: (_) => GeminiClient()),

        // ---- Feature modules --------------------------------------------------
        ...accountsModuleProviders, // Mahmoud Magdy
        ...tripsModuleProviders, // Mahmoud Ashraf
        ...exploreModuleProviders, // Rana Ali

        Provider<NotificationService>(
          create: (c) => notifications ??
              FcmNotificationService(FirebaseMessaging.instance, c.read<ProfileRepository>(), c.read<SessionState>()),
        ),
      ],
      child: const _RouterHost(),
    );
  }
}

/// Creates the GoRouter exactly once (recreating it would reset navigation)
/// and wires notifications to it.
class _RouterHost extends StatefulWidget {
  const _RouterHost();

  @override
  State<_RouterHost> createState() => _RouterHostState();
}

class _RouterHostState extends State<_RouterHost> {
  late final GoRouter _router = createRouter(context.read<SessionState>());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<NotificationService>().attach(_router);
    });
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<SettingsState>().locale;
    return MaterialApp.router(
      title: 'Egyptory',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      // Follow the phone's font-size setting, within a range every screen is
      // tested at (test/ui/text_scale_test.dart), so huge system fonts can't
      // break layouts.
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: 0.85,
        maxScaleFactor: 1.3,
        child: child!,
      ),
      theme: AppTheme.light(locale.languageCode),
      locale: locale,
      supportedLocales: SettingsState.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
