/// App-wide configuration and limits.
///
/// Flags come from `--dart-define` so nobody has to edit code to switch modes:
///
/// ```bash
/// flutter run --dart-define=USE_EMULATORS=true --dart-define=DEMO_LOCATION=true
/// ```
abstract final class AppConfig {
  /// Talk to the local Firebase emulators (auth, firestore, storage, functions)
  /// instead of the real `egyptory-d3510` project.
  static const bool useEmulators = bool.fromEnvironment('USE_EMULATORS');

  /// Host of the emulators. `10.0.2.2` is the host machine from an Android
  /// emulator. Override with `--dart-define=EMULATOR_HOST=192.168.x.x` for a
  /// physical device on the same Wi-Fi.
  static const String emulatorHost =
      String.fromEnvironment('EMULATOR_HOST', defaultValue: '10.0.2.2');

  /// Start the LocationService in simulated mode (teleport presets, walk
  /// simulator). Used for the two-emulator demo (proposal section 5D).
  static const bool demoLocation = bool.fromEnvironment('DEMO_LOCATION');

  // ---- AI (Firebase AI Logic) ----------------------------------------------
  /// Gemini model used for every AI call. Change it here only.
  static const String geminiModel = 'gemini-3.5-flash-lite';

  /// Low temperature for grounded narration / planner picks.
  static const double narrationTemperature = 0.3;

  /// Snap and Listen photos per user per day (proposal section 4F).
  static const int dailySnapLimit = 20;

  /// Longest edge (px) a photo is downscaled to before it is sent to Gemini.
  static const int snapMaxImageEdge = 768;

  // ---- Safety ---------------------------------------------------------------
  /// A photo hides itself after this many reports (Cloud Function enforces it;
  /// keep in sync with functions/src/config.ts).
  static const int reportHideThreshold = 3;

  // ---- Routing / REST -------------------------------------------------------
  /// Public OSRM demo server (walking profile). Fine for a course demo; swap
  /// for a self-hosted instance if rate-limited.
  static const String osrmBaseUrl = 'https://router.project-osrm.org';

  /// Invite deep-link scheme: egyptory://invite/<code>
  static const String inviteScheme = 'egyptory';
}
