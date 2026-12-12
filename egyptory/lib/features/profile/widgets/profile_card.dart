import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../../safety/data/safety_repository.dart';
import '../../safety/widgets/report_flow.dart';
import '../data/profile_codes.dart';
import '../data/profile_repository.dart';

/// CONTRACT, provided by Mahmoud Magdy.
/// Consumed by Mahmoud Ashraf on the join-requests screen (Fig. 8) and
/// anywhere a trip mate is shown.
///
/// Shows ONLY what the user chose to share (it reads `publicProfiles`).
/// Shows public stats and offers block/report actions for another user.
///
/// ```dart
/// ProfileCard(uid: request.requesterId, trailing: Text('86%'))
/// ```
class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key, required this.uid, this.trailing, this.onTap});

  final String uid;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PublicProfile?>(
      key: ValueKey(uid),
      stream: context.read<ProfileRepository>().watchPublicProfile(uid),
      builder: (context, snap) {
        final p = snap.data;
        final viewerUid = context.watch<SessionState?>()?.uid;
        final details = [
          if (p?.gender == Gender.female) context.l10n.profile_female,
          if (p?.gender == Gender.male) context.l10n.profile_male,
          if (p?.age != null) '${p!.age}',
          if (p?.nationality != null) countryName(p!.nationality!),
          for (final code in p?.languages ?? <String>[])
            profileLanguages[code] ?? code,
        ];
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.card),
            onTap: onTap ?? () => context.push(AppRoutes.userProfile(uid)),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.nileNavy,
                    foregroundImage: p?.photoUrl == null
                        ? null
                        : NetworkImage(p!.photoUrl!),
                    child: Text(
                      (p?.displayName.isNotEmpty ?? false)
                          ? p!.displayName.characters.first.toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p?.displayName ?? '…',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (details.isNotEmpty)
                          Text(
                            details.join(' · '),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        if (p?.homeCityId case final String cityId)
                          _HomeCity(key: ValueKey(cityId), cityId: cityId),
                        if (p != null && p.tripMateRating.count > 0)
                          Row(
                            children: [
                              RatingStars(
                                rating: p.tripMateRating.avg,
                                size: 14,
                              ),
                              Text(
                                ' ${p.tripMateRating.avg.toStringAsFixed(1)}',
                              ),
                            ],
                          ),
                        if (p != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          StatsRow(
                            items: [
                              StatItem(
                                value: '${p.plansJoined}',
                                label: context.l10n.profile_plansJoined,
                              ),
                              StatItem(
                                value: p.tripMateRating.count == 0
                                    ? '–'
                                    : p.tripMateRating.avg.toStringAsFixed(1),
                                label: context.l10n.profile_tripMateRating,
                              ),
                              StatItem(
                                value: '${p.citiesExplored}',
                                label: context.l10n.profile_citiesExplored,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (viewerUid != null && viewerUid != uid)
                    _ProfileSafetyMenu(uid: uid, viewerUid: viewerUid),
                  ?trailing,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProfileSafetyMenu extends StatelessWidget {
  const _ProfileSafetyMenu({required this.uid, required this.viewerUid});

  final String uid;
  final String viewerUid;

  Future<void> _block(BuildContext context, bool blocked) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          blocked ? l10n.profile_unblockConfirm : l10n.profile_blockConfirm,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.common_cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              blocked ? l10n.profile_unblockUser : l10n.profile_blockUser,
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final safety = context.read<SafetyRepository>();
      if (blocked) {
        await safety.unblock(viewerUid, uid);
      } else {
        await safety.block(viewerUid, uid);
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            blocked ? l10n.profile_unblocked : l10n.profile_blocked,
          ),
        ),
      );
    } catch (error) {
      showErrorSnackBar(messenger, error);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<Set<String>>(
    stream: context.read<SafetyRepository>().watchBlockedBy(viewerUid),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Tooltip(
          message: context.l10n.common_error,
          child: const Icon(Icons.error_outline, size: 20),
        );
      }
      if (!snapshot.hasData) {
        return const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      }
      final blocked = snapshot.data!.contains(uid);
      return PopupMenuButton<String>(
        tooltip: context.l10n.profile_safetyActions,
        onSelected: (action) {
          if (action == 'block') _block(context, blocked);
          if (action == 'report') {
            showReportFlow(
              context,
              reporterUid: viewerUid,
              targetType: ReportTargetType.user,
              targetId: uid,
            );
          }
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            value: 'block',
            child: Text(
              blocked
                  ? context.l10n.profile_unblockUser
                  : context.l10n.profile_blockUser,
            ),
          ),
          PopupMenuItem(
            value: 'report',
            child: Text(context.l10n.safety_report),
          ),
        ],
        icon: const Icon(Icons.more_vert),
      );
    },
  );
}

class _HomeCity extends StatefulWidget {
  const _HomeCity({super.key, required this.cityId});
  final String cityId;

  @override
  State<_HomeCity> createState() => _HomeCityState();
}

class _HomeCityState extends State<_HomeCity> {
  late final _city = context.read<PlacesRepository>().getCity(widget.cityId);

  @override
  Widget build(BuildContext context) => FutureBuilder<City?>(
    future: _city,
    builder: (context, snapshot) {
      final name = snapshot.data?.nameEn;
      return name == null
          ? const SizedBox.shrink()
          : Text(name, style: Theme.of(context).textTheme.bodySmall);
    },
  );
}
