import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../planner/planner_service.dart';
import '../../profile/data/profile_codes.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/widgets/profile_avatar.dart';
import '../../reviews/data/review_repository.dart';
import '../../trips/data/trip_repository.dart';
import '../../trips/logic/taste_catalog.dart';
import '../../trips/widgets/trip_settings_sheet.dart';
import '../data/join_request_repository.dart';
import '../widgets/plan_match_card.dart';

/// Organizer's inbox of join requests (JoinRequests wireframe, Fig. 8). The
/// first request is open: what the requester chose to share, their stats, a
/// trip-mate review, the AI's reason, Accept / Reject. The others are compact
/// rows; tap one to open it. Accepting adds the member and re-merges tastes.
class JoinRequestsScreen extends StatefulWidget {
  const JoinRequestsScreen({super.key, required this.tripId});
  final String tripId;

  @override
  State<JoinRequestsScreen> createState() => _JoinRequestsScreenState();
}

class _JoinRequestsScreenState extends State<JoinRequestsScreen> {
  final _busy = <String>{};
  String? _open; // requester whose card is expanded (default: the first)

  Future<void> _decide(JoinRequest r, {required bool accept}) async {
    final joins = context.read<JoinRequestRepository>();
    final trips = context.read<TripRepository>();
    final planner = context.read<PlannerService>();
    final db = context.read<Db>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    setState(() => _busy.add(r.requesterId));
    try {
      if (accept) {
        await joins.accept(widget.tripId, r);
        await trips.mergeTastes(widget.tripId, planner.mergeTastes);
        final name = (await db.publicProfile(r.requesterId).get()).data()?.displayName ?? '';
        messenger.showSnackBar(SnackBar(content: Text(l10n.join_accepted(name))));
      } else {
        await joins.reject(widget.tripId, r.requesterId);
      }
    } catch (e) {
      showErrorSnackBar(messenger, e);
    } finally {
      if (mounted) setState(() => _busy.remove(r.requesterId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(),
      body: StreamBuilder<Trip?>(
        stream: context.read<TripRepository>().watchTrip(widget.tripId),
        builder: (context, tripSnap) => asyncView(tripSnap, (trip) {
          if (trip == null) return const EmptyState(icon: Icons.route_outlined);
          return StreamBuilder<List<JoinRequest>>(
            stream: context.read<JoinRequestRepository>().watchPending(widget.tripId),
            builder: (context, snap) => asyncView(snap, (requests) {
              final open = requests.any((r) => r.requesterId == _open) ? _open : requests.firstOrNull?.requesterId;
              return ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.lg),
                children: [
                  _header(context, trip, requests.length),
                  const SizedBox(height: AppSpacing.md),
                  if (requests.isEmpty) EmptyState(message: l10n.join_noRequests, icon: Icons.inbox_outlined),
                  for (final r in requests)
                    Padding(
                      key: ValueKey(r.requesterId),
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: _RequesterCard(
                        request: r,
                        expanded: r.requesterId == open,
                        busy: _busy.contains(r.requesterId),
                        onOpen: () => setState(() => _open = r.requesterId),
                        onAccept: () => _decide(r, accept: true),
                        onReject: () => _decide(r, accept: false),
                      ),
                    ),
                  if (requests.isNotEmpty)
                    Text(l10n.join_footnote, style: Theme.of(context).textTheme.bodySmall),
                ],
              );
            }),
          );
        }),
      ),
    );
  }

  Widget _header(BuildContext context, Trip trip, int pending) {
    final l10n = context.l10n;
    final limits = limitLabels(context, trip);
    final who = limits.isEmpty ? l10n.join_everyone : limits.join(' · ');
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            PosterTitle(l10n.join_requestsTitle, size: 46, maxLines: 2),
            Text(
              trip.isPublic ? l10n.join_yourPublicPlan(trip.title) : l10n.join_yourPrivatePlan(trip.title),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
            ),
          ]),
        ),
        if (pending > 0)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Pill(l10n.join_newCount(pending), background: AppColors.lapisBlue, foreground: AppColors.white),
          ),
      ]),
      const SizedBox(height: AppSpacing.md),
      InfoBanner(
        icon: trip.isPublic ? Icons.lock_outline : Icons.public_off_outlined,
        text: trip.isPublic ? l10n.join_whoCanRequestLine(who) : l10n.join_privateHint,
        actionLabel: l10n.join_edit,
        onAction: () => showTripSettingsSheet(context, trip),
      ),
    ]);
  }
}

/// One requester. Shows only what they chose to share (their public profile).
class _RequesterCard extends StatelessWidget {
  const _RequesterCard({
    required this.request,
    required this.expanded,
    required this.busy,
    required this.onOpen,
    required this.onAccept,
    required this.onReject,
  });

  final JoinRequest request;
  final bool expanded;
  final bool busy;
  final VoidCallback onOpen;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) => StreamBuilder<PublicProfile?>(
        stream: context.read<ProfileRepository>().watchPublicProfile(request.requesterId),
        builder: (context, snap) {
          final p = snap.data;
          return expanded ? _full(context, p) : _compact(context, p);
        },
      );

  int? get _percent => request.matchScore == null ? null : (request.matchScore! * 100).round();

  /// "Female", "24", "France", "EN · FR": only the details they share.
  List<String> _details(BuildContext context, PublicProfile? p) => [
        if (p?.gender == Gender.female) context.l10n.join_female,
        if (p?.gender == Gender.male) context.l10n.join_male,
        if (p?.age != null) '${p!.age}',
        if (p?.nationality != null) countryName(p!.nationality!),
        if (p?.languages != null && p!.languages!.isNotEmpty) p.languages!.join(' · ').toUpperCase(),
      ];

  Widget _compact(BuildContext context, PublicProfile? p) {
    final text = Theme.of(context).textTheme;
    final line = [..._details(context, p).take(3), if (p != null) context.l10n.join_plansJoinedN(p.plansJoined)];
    return AppCard(
      onTap: onOpen,
      child: Row(children: [
        ProfileAvatar(
          uid: request.requesterId,
          name: p?.displayName ?? '?',
          photoUrl: p?.photoUrl,
          size: 40,
          tone: AvatarTone.gold,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p?.displayName ?? '…', style: text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(line.join(' · '),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodyMedium?.copyWith(color: AppColors.inkMuted)),
          ]),
        ),
        if (_percent != null) MatchBadge(percent: _percent!, style: MatchBadgeStyle.soft),
      ]),
    );
  }

  Widget _full(BuildContext context, PublicProfile? p) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final rating = p == null || p.tripMateRating.count == 0 ? '–' : p.tripMateRating.avg.toStringAsFixed(1);
    final tastes = request.tastes.map(TasteCatalog.label).join(' · ');
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ProfileAvatar(
            uid: request.requesterId,
            name: p?.displayName ?? '?',
            photoUrl: p?.photoUrl,
            size: 52,
            tone: AvatarTone.lapis,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p?.displayName ?? '…', style: text.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: [
                for (final d in _details(context, p)) Pill(d, background: AppColors.skyTint, dense: true),
              ]),
            ]),
          ),
          if (_percent != null) ...[
            const SizedBox(width: AppSpacing.sm),
            MatchBadge(percent: _percent!, style: MatchBadgeStyle.circle, size: 52),
          ],
        ]),
        // StatsRow draws its own top and bottom rules.
        const SizedBox(height: AppSpacing.md),
        StatsRow(items: [
          StatItem(value: '${p?.plansJoined ?? 0}', label: l10n.join_plansJoined),
          StatItem(value: rating, label: l10n.join_tripMateRating),
          StatItem(value: '${p?.citiesExplored ?? 0}', label: l10n.join_citiesExplored),
        ]),
        const SizedBox(height: AppSpacing.md),
        _TripMateReview(uid: request.requesterId),
        if (request.matchReason != null) ...[
          const SizedBox(height: AppSpacing.sm),
          AiCallout(text: request.matchReason!, dense: true),
        ] else if (tastes.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text('${l10n.join_myTastes}: $tastes', style: text.bodyMedium),
        ],
        if (request.message != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text('“${request.message}”', style: text.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: profileTap(context, request.requesterId),
            icon: const Icon(Icons.person_outline),
            label: Text(l10n.join_viewProfile),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(children: [
          Expanded(
            child: AppButton(
              l10n.join_accept,
              icon: Icons.check_rounded,
              variant: AppButtonVariant.navy,
              size: AppButtonSize.medium,
              loading: busy,
              onPressed: onAccept,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AppButton(
              l10n.join_reject,
              icon: Icons.close_rounded,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.medium,
              onPressed: busy ? null : onReject,
            ),
          ),
        ]),
      ]),
    );
  }
}

/// "From their trip mates": the newest trip-mate review, if any.
class _TripMateReview extends StatelessWidget {
  const _TripMateReview({required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Review>>(
        stream: context.read<ReviewRepository>().watchReviews(ReviewTargetType.tripMate, uid),
        builder: (context, snap) {
          final review = snap.data?.firstOrNull;
          if (review == null) return const SizedBox.shrink();
          final text = Theme.of(context).textTheme;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(context.l10n.join_fromTripMates, style: text.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            AppCard(
              tone: AppCardTone.soft,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                RatingStars(rating: review.rating.toDouble(), size: 16),
                const SizedBox(height: AppSpacing.xs),
                Text('“${review.text}” · ${review.authorName}', style: text.bodyMedium),
              ]),
            ),
          ]);
        },
      );
}
