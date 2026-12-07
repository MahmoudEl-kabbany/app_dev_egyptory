import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/services/local_cache.dart';
import 'firebase_options.dart';

/// Entry point.
///
///   flutter run                                         → real Firebase project (egyptory-d3510)
///   flutter run --dart-define=USE_EMULATORS=true        → local emulators (recommended for dev)
///   flutter run --dart-define=DEMO_LOCATION=true        → start with simulated GPS
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // App Check: debug provider in debug builds (register the debug token printed
  // in logcat in Firebase console → App Check), Play Integrity / DeviceCheck
  // in release. Protects Firebase AI Logic (Gemini) from other clients.
  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode ? const AndroidDebugProvider() : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode ? const AppleDebugProvider() : const AppleDeviceCheckProvider(),
  );

  if (AppConfig.useEmulators) {
    const host = AppConfig.emulatorHost;
    FirebaseFunctions.instanceFor(region: 'europe-west1').useFunctionsEmulator(host, 5001);
    await FirebaseAuth.instance.useAuthEmulator(host, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(host, 8085);
    await FirebaseStorage.instance.useStorageEmulator(host, 9199);
    debugPrint('Egyptory: using Firebase emulators at $host');
  }

  // Fonts are fetched once, then cached on device (works offline afterwards).
  GoogleFonts.config.allowRuntimeFetching = true;

  final cache = await HiveLocalCache.init();

  runApp(EgyptoryApp(
    auth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
    cache: cache,
  ));
}
