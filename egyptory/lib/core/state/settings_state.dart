import 'package:flutter/material.dart';

import '../services/local_cache.dart';

/// Language (and later theme) preference, persisted in the Hive settings box.
/// Switching to Arabic flips the whole app to right-to-left automatically.
///
/// ```dart
/// context.read<SettingsState>().setLocale(const Locale('ar'));
/// ```
class SettingsState extends ChangeNotifier {
  SettingsState(this._cache) : _locale = Locale(_cache.localeCode ?? 'en');

  final LocalCache _cache;
  Locale _locale;

  static const supportedLocales = [Locale('en'), Locale('ar')];

  Locale get locale => _locale;
  String get languageCode => _locale.languageCode;
  bool get isArabic => _locale.languageCode == 'ar';

  Future<void> setLocale(Locale locale) async {
    if (locale == _locale) return;
    _locale = locale;
    notifyListeners();
    await _cache.setLocaleCode(locale.languageCode);
  }

  Future<void> toggleLanguage() => setLocale(isArabic ? const Locale('en') : const Locale('ar'));
}
