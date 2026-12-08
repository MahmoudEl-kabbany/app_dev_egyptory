import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../../reviews/data/review_repository.dart';
import '../../safety/data/safety_repository.dart';
import '../../safety/widgets/report_flow.dart';
import '../data/profile_codes.dart';
import '../data/profile_repository.dart';

class PublicProfileScreen extends StatelessWidget {
  const PublicProfileScreen({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.profile_publicTitle)),
    body: StreamBuilder<PublicProfile?>(
      stream: context.read<ProfileRepository>().watchPublicProfile(uid),
      builder: (context, snapshot) => asyncView(snapshot, (profile) {
        if (profile == null) {
          return EmptyState(
            message: context.l10n.profile_notFound,
            icon: Icons.person_outline,
          );
        }
        return _PublicProfileContent(profile: profile);
      }),
    ),
  );
}

class _PublicProfileContent extends StatelessWidget {
  const _PublicProfileContent({required this.profile});

  final PublicProfile profile;

  @override
  Widget build(BuildContext context) {
    final uid = context.read<SessionState>().uid;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      children: [
        _ProfileHeader(profile: profile),
        const SizedBox(height: AppSpacing.md),
        StatsRow(
          items: [
            StatItem(
              value: '${profile.plansJoined}',
              label: context.l10n.profile_plansJoined,
            ),
            StatItem(
              value: profile.tripMateRating.count == 0
                  ? '–'
                  : profile.tripMateRating.avg.toStringAsFixed(1),
              label: context.l10n.profile_tripMateRating,
            ),
            StatItem(
              value: '${profile.citiesExplored}',
              label: context.l10n.profile_citiesExplored,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        SectionTitle(context.l10n.profile_recentReviews),
        const SizedBox(height: AppSpacing.sm),
        _RecentTripMateReviews(uid: profile.uid, viewerUid: uid),
        if (uid != null && uid != profile.uid) ...[
          const SizedBox(height: AppSpacing.lg),
          _ProfileSafetyActions(profile: profile, viewerUid: uid),
        ],
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final PublicProfile profile;

  @override
  Widget build(BuildContext context) {
    final details = [
      if (profile.gender == Gender.female) context.l10n.profile_female,
      if (profile.gender == Gender.male) context.l10n.profile_male,
      if (profile.age != null) '${profile.age}',
      if (profile.nationality != null) countryName(profile.nationality!),
      for (final code in profile.languages ?? <String>[])
        profileLanguages[code] ?? code,
    ];
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.lapisBlue,
                foregroundImage: profile.photoUrl == null
                    ? null
                    : NetworkImage(profile.photoUrl!),
                child: Text(
                  profile.displayName.isEmpty
                      ? '?'
                      : profile.displayName.characters.first.toUpperCase(),
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(color: AppColors.white),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.displayName,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    if (details.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final detail in details)
                            Pill(
                              detail,
                              background: AppColors.skyTint,
                              dense: true,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (profile.homeCityId != null) ...[
            const SizedBox(height: AppSpacing.sm),
            _HomeCity(cityId: profile.homeCityId!),
          ],
        ],
      ),
    );
  }
}

class _HomeCity extends StatelessWidget {
  const _HomeCity({required this.cityId});

  final String cityId;

  @override
  Widget build(BuildContext context) => FutureBuilder<City?>(
    future: context.read<PlacesRepository>().getCity(cityId),
    builder: (context, snapshot) {
      final name = snapshot.data?.nameEn;
      return name == null
          ? const SizedBox.shrink()
          : Text(
              '${context.l10n.profile_homeCity}: $name',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.inkMuted),
            );
    },
  );
}

class _RecentTripMateReviews extends StatelessWidget {
  const _RecentTripMateReviews({required this.uid, required this.viewerUid});

  final String uid;
  final String? viewerUid;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Review>>(
    stream: context.read<ReviewRepository>().watchReviews(
      ReviewTargetType.tripMate,
      uid,
    ),
    builder: (context, snapshot) => asyncView(snapshot, (reviews) {
      if (reviews.isEmpty) {
        return EmptyState(
          message: context.l10n.profile_noReviews,
          icon: Icons.rate_review_outlined,
        );
      }
      return Column(
        children: [
          for (final review in reviews.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                tone: AppCardTone.soft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            review.authorName,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        RatingStars(rating: review.rating.toDouble(), size: 16),
                        if (viewerUid != null && viewerUid != review.authorId)
                          IconButton(
                            tooltip: context.l10n.safety_report,
                            icon: const Icon(Icons.flag_outlined),
                            onPressed: () => showReportFlow(
                              context,
                              reporterUid: viewerUid!,
                              targetType: ReportTargetType.review,
                              targetId: review.id,
                            ),
                          ),
                      ],
                    ),
                    if (review.text.isNotEmpty) Text(review.text),
                  ],
                ),
              ),
            ),
        ],
      );
    }),
  );
}

class _ProfileSafetyActions extends StatelessWidget {
  const _ProfileSafetyActions({required this.profile, required this.viewerUid});

  final PublicProfile profile;
  final String viewerUid;

  Future<void> _toggleBlock(BuildContext context, bool blocked) async {
    final l10n = context.l10n;
    final confirm = await showDialog<bool>(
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
    if (confirm != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final safety = context.read<SafetyRepository>();
      if (blocked) {
        await safety.unblock(viewerUid, profile.uid);
      } else {
        await safety.block(viewerUid, profile.uid);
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
    builder: (context, snapshot) => asyncView(snapshot, (blockedUsers) {
      final isBlocked = blockedUsers.contains(profile.uid);
      return Row(
        children: [
          Expanded(
            child: AppButton(
              isBlocked
                  ? context.l10n.profile_unblockUser
                  : context.l10n.profile_blockUser,
              variant: isBlocked
                  ? AppButtonVariant.outline
                  : AppButtonVariant.navy,
              size: AppButtonSize.medium,
              onPressed: () => _toggleBlock(context, isBlocked),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AppButton(
              context.l10n.safety_report,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.medium,
              icon: Icons.flag_outlined,
              onPressed: () => showReportFlow(
                context,
                reporterUid: viewerUid,
                targetType: ReportTargetType.user,
                targetId: profile.uid,
              ),
            ),
          ),
        ],
      );
    }),
  );
}
