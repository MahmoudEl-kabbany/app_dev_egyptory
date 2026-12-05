import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../trips/data/trip_repository.dart';
import '../../trips/logic/taste_catalog.dart';
import '../../trips/widgets/trip_widgets.dart';
import '../logic/public_plan_filter.dart';

/// Short labels for a trip's join limits, e.g. ["Women only", "Ages 20–35"].
List<String> limitLabels(BuildContext context, Trip t) {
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
    if (spots != null) l10n.join_spots(spots),
  ];
}

/// One public plan in "Join a trip" (Fig. 7): match %, limits, the one-line
/// reason, and the request button whose state follows the user's request.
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
    final lang = context.lang;
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(trip.title, style: text.titleMedium)),
              if (score != null)
                Pill(l10n.join_match((score! * 100).round()), background: AppColors.lapisBlue, foreground: AppColors.white),
            ]),
            Text('$cityName · ${tripDateRange(trip, lang)} · ${l10n.trips_dayCount(trip.dayCount)}', style: text.bodySmall),
            const SizedBox(height: AppSpacing.sm),
            Row(children: [
              MemberAvatars(uids: trip.memberIds, size: 24),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: [
                  for (final l in limitLabels(context, trip)) Pill(l, background: AppColors.goldTint),
                ]),
              ),
            ]),
            if (trip.mergedTastes.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(trip.mergedTastes.take(5).map((t) => TasteCatalog.label(t, lang)).join(' · '), style: text.bodySmall),
            ],
            if (reason.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(reason, style: text.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
            ],
            const SizedBox(height: AppSpacing.sm),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => showPlanPreviewSheet(context, trip),
                  child: Text(l10n.join_viewPlan),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: _requestButton(context)),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _requestButton(BuildContext context) {
    final l10n = context.l10n;
    return switch (request?.status) {
      JoinRequestStatus.pending => OutlinedButton.icon(
          onPressed: onCancel,
          icon: const Icon(Icons.hourglass_top, size: 18),
          label: Text(l10n.join_cancelRequest),
        ),
      JoinRequestStatus.accepted => FilledButton(
          onPressed: () => context.go(AppRoutes.trip(trip.id)),
          child: Text(l10n.join_openTrip),
        ),
      JoinRequestStatus.rejected => FilledButton(onPressed: null, child: Text(l10n.join_rejected)),
      _ => FilledButton(onPressed: onRequest, child: Text(l10n.join_request)),
    };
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
            return ListView(
              controller: scroll,
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                PosterTitle(l10n.join_preview, size: 26),
                Text(trip.title, style: Theme.of(ctx).textTheme.titleMedium),
                if (stops.isEmpty) EmptyState(message: l10n.trips_noStops, icon: Icons.map_outlined),
                for (var d = 0; d < trip.dayCount; d++) ...[
                  if (stops.any((s) => s.dayIndex == d)) SectionTitle(l10n.trips_dayN(d + 1)),
                  for (final s in stops.where((s) => s.dayIndex == d).toList()..sort((a, b) => a.order.compareTo(b.order)))
                    ListTile(
                      dense: true,
                      leading: Text(s.startTime ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
                      title: Text(s.placeName),
                      trailing: s.isFeatured ? const FeaturedBadge() : null,
                    ),
                ],
              ],
            );
          }),
        ),
      ),
    );
