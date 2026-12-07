import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// `context.l10n.explore_title` shortcut.
extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get lang => Localizations.localeOf(this).languageCode;
}
