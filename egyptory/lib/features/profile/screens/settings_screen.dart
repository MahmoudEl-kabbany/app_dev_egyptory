import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/state/session_state.dart';
import '../../../core/widgets/widgets.dart';

/// OWNER: Mahmoud Magdy. The UI is English only, so there is no language option.
/// TODO(magdy): premium toggle, notification preferences.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings_title)),
      body: ListView(
        children: [
          const Divider(),
          ListTile(
            leading: const Icon(Icons.block_outlined),
            title: Text(l10n.profile_blockedUsers),
            onTap: () => context.push(AppRoutes.profileBlocked),
          ),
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
