import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/state/session_state.dart';
import '../../../core/widgets/widgets.dart';
import '../data/profile_repository.dart';

/// OWNER: Mahmoud Magdy. The UI is English only, so there is no language option.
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
          Consumer<SessionState>(
            builder: (context, session, _) => SwitchListTile(
              secondary: const Icon(Icons.workspace_premium_outlined),
              title: Text(l10n.profile_premiumTitle),
              subtitle: Text(l10n.profile_premiumHelp),
              value: session.isPremium,
              onChanged: session.uid == null
                  ? null
                  : (value) async {
                      try {
                        await context.read<ProfileRepository>().setPremium(
                          session.uid!,
                          value,
                        );
                      } catch (error) {
                        if (context.mounted) {
                          showErrorSnackBar(
                            ScaffoldMessenger.of(context),
                            error,
                          );
                        }
                      }
                    },
            ),
          ),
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
