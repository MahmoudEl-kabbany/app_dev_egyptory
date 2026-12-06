import 'package:flutter/material.dart';

import '../services/local_cache.dart';

/// App-wide settings. The UI is English only: the locale is fixed and there is
/// no language switch and no right-to-left mode. Arabic appears only as content
/// (poster titles, `nameAr`, Arabic narration), drawn with `ArabicText`.
///
/// Per-feature choices such as the narration language (English | Arabic) are
/// NOT app locale: keep them in `LocalCache` next to the feature.
class SettingsState extends ChangeNotifier {
  /// [cache] is kept so later preferences (theme, ...) can be persisted here.
  SettingsState([LocalCache? cache]);

  static const supportedLocales = [Locale('en')];

  Locale get locale => const Locale('en');
  String get languageCode => 'en';
}
