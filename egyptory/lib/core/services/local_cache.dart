import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// Offline cache (Hive). Proposal: "Plans, narrations, drafts and settings
/// available without a signal".
///
/// Firestore already caches documents you've listened to (offline persistence
/// is on by default on Android/iOS), so trips/stops/places mostly "just work"
/// offline. Use this cache for things Firestore doesn't cover:
///   * [settingsBox]: language, theme, onboarding flags
///   * [plansBox]: a JSON snapshot of the active trip plan for instant cold start
///   * [narrationsBox]: narration text keyed by DocIds.narration() for offline playback
///   * [draftsBox]: unsent reviews / tips / trip drafts
///
/// Values are JSON-like (Map/List/String/num/bool), so no Hive adapters or
/// codegen are needed. Get it with `context.read<LocalCache>()`.
abstract class LocalCache {
  static const settingsBox = 'settings';
  static const plansBox = 'plans';
  static const narrationsBox = 'narrations';
  static const draftsBox = 'drafts';
  static const allBoxes = [settingsBox, plansBox, narrationsBox, draftsBox];

  T? get<T>(String box, String key);
  Future<void> put(String box, String key, Object? value);
  Future<void> delete(String box, String key);

  /// Reads a stored map back as `Map<String, dynamic>`.
  Map<String, dynamic>? getMap(String box, String key) {
    final v = get<Object>(box, key);
    return v is Map ? Map<String, dynamic>.from(v) : null;
  }

  String? get localeCode => get<String>(settingsBox, 'locale');
  Future<void> setLocaleCode(String code) => put(settingsBox, 'locale', code);
}

/// Real implementation backed by Hive boxes.
class HiveLocalCache extends LocalCache {
  HiveLocalCache._();

  /// Call once in main() before runApp.
  static Future<HiveLocalCache> init() async {
    await Hive.initFlutter();
    for (final b in LocalCache.allBoxes) {
      await Hive.openBox<dynamic>(b);
    }
    return HiveLocalCache._();
  }

  Box<dynamic> _box(String name) => Hive.box<dynamic>(name);

  @override
  T? get<T>(String box, String key) => _box(box).get(key) as T?;

  @override
  Future<void> put(String box, String key, Object? value) => _box(box).put(key, value);

  @override
  Future<void> delete(String box, String key) => _box(box).delete(key);
}

/// In-memory implementation for tests.
class MemoryLocalCache extends LocalCache {
  final Map<String, Map<String, Object?>> _data = {};

  @override
  T? get<T>(String box, String key) => _data[box]?[key] as T?;

  @override
  Future<void> put(String box, String key, Object? value) async => (_data[box] ??= {})[key] = value;

  @override
  Future<void> delete(String box, String key) async => _data[box]?.remove(key);
}
