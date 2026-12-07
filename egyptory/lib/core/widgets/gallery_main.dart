import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../services/local_cache.dart';
import '../state/settings_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'widget_gallery_screen.dart';

/// Stand-alone entry point for the widget gallery. No Firebase, no sign-in, so
/// it starts fast on Chrome or an emulator:
///
/// ```bash
/// flutter run -d chrome -t lib/core/widgets/gallery_main.dart
/// ```
///
/// The page is clamped to a 390px-wide column (the wireframe width) so it can
/// be compared with docs/wireframes side by side.
void main() => runApp(const _GalleryApp());

class _GalleryApp extends StatelessWidget {
  const _GalleryApp();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SettingsState>(
      create: (_) => SettingsState(MemoryLocalCache()),
      child: Consumer<SettingsState>(
        builder: (context, settings, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: settings.locale,
          supportedLocales: SettingsState.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.light(settings.languageCode),
          builder: (context, child) => ColoredBox(
            color: AppColors.skyTint,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 390),
                child: ClipRect(child: child),
              ),
            ),
          ),
          home: const WidgetGalleryScreen(),
        ),
      ),
    );
  }
}
