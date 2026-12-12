import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/session_state.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../safety/data/safety_repository.dart';
import '../data/profile_repository.dart';

class BlockedUsersScreen extends StatelessWidget {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<SessionState>().uid;
    if (uid == null) return const ErrorView();
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.profile_blockedUsers)),
      body: StreamBuilder<Set<String>>(
        stream: context.read<SafetyRepository>().watchBlockedBy(uid),
        builder: (context, snapshot) => asyncView(snapshot, (blocked) {
          if (blocked.isEmpty) {
            return EmptyState(
              message: context.l10n.profile_noBlockedUsers,
              icon: Icons.block_outlined,
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screen),
            children: [
              for (final blockedUid in blocked)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _BlockedUserRow(uid: blockedUid, blockerUid: uid),
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _BlockedUserRow extends StatelessWidget {
  const _BlockedUserRow({required this.uid, required this.blockerUid});

  final String uid;
  final String blockerUid;

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: context.read<ProfileRepository>().watchPublicProfile(uid),
    builder: (context, snapshot) => asyncView(snapshot, (profile) {
      final name = profile?.displayName ?? uid;
      final l10n = context.l10n;
      return AppCard(
        child: Row(
          children: [
            Expanded(
              child: Text(name, style: Theme.of(context).textTheme.titleMedium),
            ),
            TextButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                try {
                  await context.read<SafetyRepository>().unblock(
                    blockerUid,
                    uid,
                  );
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.profile_unblocked)),
                  );
                } catch (error) {
                  showErrorSnackBar(messenger, error);
                }
              },
              child: Text(context.l10n.profile_unblockUser),
            ),
          ],
        ),
      );
    }),
  );
}
