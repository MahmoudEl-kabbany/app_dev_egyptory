import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../trips/data/trip_repository.dart';
import '../../trips/widgets/place_art.dart';
import '../../trips/widgets/trip_widgets.dart';
import '../logic/public_plan_filter.dart';

/// Short labels for a trip's join limits, e.g. ["Women only", "Ages 20 to 35"].
/// [withSpots] adds "3 spots left" (the requests header); plan cards show
/// "3 of 5 joined" in their subtitle instead.
List<String> limitLabels(BuildContext context, Trip t, {bool withSpots = true}) {
  final l10n = context.l10n;
  final l = t.joinLimits;
  final spots = spotsLeft(t);
  return [
    if (l.gender == Gender.female) l10n.trips_womenOnly,
    if (l.minAge != null && l.maxAge != null)
      l10n.join_ages(l.minAge!, l.maxAge!)
    else if (l.minAge != null)
      l10n.join_agesFrom(l.minAge!)
    else if (l.maxAge != null)
      l10n.join_agesUpTo(l.maxAge!),
    if (withSpots && spots != null) l10n.join_spots(spots),
  ];
}

/// One public plan in "Join a trip" (Discover wireframe, Fig. 7): the city's
/// art with the match % and limits, "Sat · 1 day · 3 of 5 joined · by Mariam",
/// the AI's one-line reason, then Request to join and View plan. The request
/// button follows the user's request (pending, accepted, rejected).
class PlanMatchCard extends StatelessWidget {
  const PlanMatchCard({
    super.key,
    required this.trip,
    required this.cityName,
    this.score,
    this.reason = '',
    required this.request,
    required this.onRequest,
    required this.onCancel,
  });

  final Trip trip;
  final String cityName;
  final double? score; // null hides the match pill (All plans tab)
  final String reason;
  final JoinRequest? request;
  final VoidCallback onRequest;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final max = trip.joinLimits.maxMembers;
    final joined = max == null
        ? l10n.join_joinedCount(trip.memberIds.length)
        : l10n.join_joinedOf(trip.memberIds.length, max);
    return AppCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TripCover(
            trip: trip,
            builder: (context, image) => PosterCard(
              height: 112,
              radius: 0,
              image: image,
              art: artForCity(trip.cityId),
              topStart: Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.xs, children: [
                if (score != null) MatchBadge(percent: (score! * 100).round()),
                for (final l in limitLabels(context, trip, withSpots: false)) Pill(l, background: AppColors.white),
              ]),
              bottomEnd: MemberAvatars(uids: trip.memberIds),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.md),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(trip.title, style: text.titleLarge),
              const SizedBox(height: 2),
              _Subtitle(trip: trip, prefix: '${DateFormat('EEE').format(trip.startDate)} · '
                  '${l10n.trips_dayCount(trip.dayCount)} · $joined'),
              if (reason.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                AiCallout(text: reason, dense: true),
              ],
              const SizedBox(height: AppSpacing.md),
              Row(children: [
                Expanded(flex: 3, child: _requestButton(context)),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  flex: 2,
                  child: AppButton(
                    l10n.join_viewPlan,
                    variant: AppButtonVariant.outline,
                    size: AppButtonSize.medium,
                    onPressed: () => showPlanPreviewSheet(context, trip),
                  ),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _requestButton(BuildContext context) {
    final l10n = context.l10n;
    return switch (request?.status) {
      JoinRequestStatus.pending => AppButton(
          l10n.join_cancelRequest,
          icon: Icons.hourglass_top,
          variant: AppButtonVariant.outline,
          size: AppButtonSize.medium,
          onPressed: onCancel,
        ),
      JoinRequestStatus.accepted => AppButton(
          l10n.join_openTrip,
          size: AppButtonSize.medium,
          onPressed: () => context.go(AppRoutes.trip(trip.id)),
        ),
      JoinRequestStatus.rejected => AppButton(l10n.join_rejected, size: AppButtonSize.medium, onPressed: null),
      _ => AppButton(l10n.join_request, size: AppButtonSize.medium, onPressed: onRequest),
    };
  }
}

/// "Sat · 1 day · 3 of 5 joined · by Mariam" (organizer's public name;
/// "(solo)" when they're the only member so far).
class _Subtitle extends StatelessWidget {
  const _Subtitle({required this.trip, required this.prefix});
  final Trip trip;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FutureBuilder<String?>(
      future: context.read<Db>().publicProfile(trip.organizerId).get().then((s) => s.data()?.displayName),
      builder: (context, snap) {
        final name = snap.data;
        final by = name == null ? '' : ' · ${trip.memberIds.length == 1 ? l10n.join_bySolo(name) : l10n.join_by(name)}';
        return Text('$prefix$by', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted));
      },
    );
  }
}

/// Read-only list of a public trip's stops, so travelers can look before
/// they ask (rules let anyone signed in read stops of a PUBLIC trip).
Future<void> showPlanPreviewSheet(BuildContext context, Trip trip) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (ctx, scroll) => StreamBuilder<List<Stop>>(
          stream: ctx.read<TripRepository>().watchStops(trip.id),
          builder: (ctx, snap) => asyncView(snap, (stops) {
            final l10n = ctx.l10n;
            final text = Theme.of(ctx).textTheme;
            return ListView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.lg),
              children: [
                PosterTitle(l10n.join_preview, size: 30),
                Text(trip.title, style: text.titleMedium),
                if (stops.isEmpty) EmptyState(message: l10n.trips_noStops, icon: Icons.map_outlined),
                for (var d = 0; d < trip.dayCount; d++) ...[
                  if (stops.any((s) => s.dayIndex == d)) SectionTitle(l10n.trips_dayN(d + 1)),
                  for (final s in stops.where((s) => s.dayIndex == d).toList()..sort((a, b) => a.order.compareTo(b.order)))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                      child: Row(children: [
                        SizedBox(width: 56, child: Text(s.startTime ?? '', style: text.titleSmall)),
                        PosterThumb(size: 46, art: artForCity(trip.cityId)),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(child: Text(s.placeName, style: text.titleMedium)),
                        if (s.isFeatured) const FeaturedBadge(),
                      ]),
                    ),
                ],
              ],
            );
          }),
        ),
      ),
    );
