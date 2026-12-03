import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/state/session_state.dart';
import '../../../core/state/settings_state.dart';
import '../../../core/widgets/widgets.dart';

/// OWNER: Mahmoud Magdy. Language switch (Arabic flips the app to RTL).
/// TODO(magdy): premium toggle, notification preferences.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsState>();
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings_title)),
      body: ListView(
        children: [
          ListTile(title: Text(l10n.settings_language)),
          RadioGroup<String>(
            groupValue: settings.languageCode,
            onChanged: (v) => settings.setLocale(Locale(v ?? 'en')),
            child: Column(
              children: [
                RadioListTile(value: 'en', title: Text(l10n.settings_english)),
                RadioListTile(value: 'ar', title: Text(l10n.settings_arabic)),
              ],
            ),
          ),
          const Divider(),
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.bug_report_outlined),
              title: const Text('Developer tools'),
              subtitle: const Text('Location simulator, route index'),
              onTap: () => context.push(AppRoutes.dev),
            ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(l10n.auth_signOut),
            onTap: () => context.read<SessionState>().signOut(),
          ),
        ],
      ),
    );
  }
}
