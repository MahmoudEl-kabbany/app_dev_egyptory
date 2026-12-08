import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../widgets/profile_card.dart';

/// OWNER: Mahmoud Magdy. STARTER profile tab: your card, links, sign out.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionState>();
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            PosterTitle(l10n.nav_profile),
            const SizedBox(height: AppSpacing.md),
            if (session.uid != null) ProfileCard(uid: session.uid!),
            const SizedBox(height: AppSpacing.md),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.profile_edit),
              onTap: () => context.push(session.user!.isRestaurantOwner ? AppRoutes.ownerProfileEdit : AppRoutes.profileEdit),
            ),
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: Text(l10n.profile_privacy),
              onTap: () => context.push(session.user!.isRestaurantOwner ? AppRoutes.ownerProfilePrivacy : AppRoutes.profilePrivacy),
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: Text(l10n.settings_title),
              onTap: () => context.push(AppRoutes.settings),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(l10n.auth_signOut),
              onTap: () => session.signOut(),
            ),
          ],
        ),
      ),
    );
  }
}
