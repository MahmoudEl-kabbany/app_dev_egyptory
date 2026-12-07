import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../planner/planner_service.dart';
import '../data/trip_repository.dart';
import '../logic/plan_timeline.dart';
import '../widgets/stop_card.dart';
import '../widgets/trip_live_builder.dart';
import '../widgets/trip_widgets.dart';

/// The ordered day plan (Fig. 4): a timeline per day with walking minutes,
/// "Rebuild from here" for editors, and "Invite friends".
class DayPlanScreen extends StatefulWidget {
  const DayPlanScreen({super.key, required this.tripId});
  final String tripId;

  @override
  State<DayPlanScreen> createState() => _DayPlanScreenState();
}

class _DayPlanScreenState extends State<DayPlanScreen> {
  int _day = 0;
  bool _busy = false;

  /// Keeps the stops up to and including [from] unchanged, asks the planner
  /// for what comes after [from] (avoiding every place already in the trip)
  /// and appends it. The planner's times are kept: no retime.
  Future<void> _rebuildFrom(TripLive live, Stop from) async {
    final repo = context.read<TripRepository>();
    final planner = context.read<PlannerService>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final day = live.stopsOfDay(_day);
      final kept = day.takeWhile((s) => s.id != from.id).toList()..add(from);
      final keptPlaces = {for (final s in kept) s.placeId};
      final otherDays = {for (final s in live.stops) if (s.dayIndex != _day) s.placeId};
      final generated = await planner.generatePlan(PlanRequest(
        trip: live.trip,
        dayIndex: _day,
        memberTastes: live.memberTastes,
        startAfter: from,
        avoidPlaceIds: [...keptPlaces, ...otherDays],
      ));
      // Safety net in case a place slips through.
      final rest = generated.where((s) => !keptPlaces.contains(s.placeId)).toList();
      await repo.replaceStops(widget.tripId, _day, reorderOnly([...kept, ...rest], dayIndex: _day));
    } catch (e) {
      showErrorSnackBar(messenger, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TripLiveBuilder(
      tripId: widget.tripId,
      builder: (context, live) {
        final trip = live.trip;
        if (_day >= trip.dayCount) _day = 0;
        final day = live.stopsOfDay(_day);
        return Scaffold(
          body: CustomScrollView(slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 200,
              flexibleSpace: FlexibleSpaceBar(
                background: PosterHeader(title: live.cityName(context.lang), height: 200),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.md),
              sliver: SliverList.list(children: [
                Row(children: [
                  Expanded(child: PosterTitle('${l10n.trips_dayCount(trip.dayCount)} · ${live.cityName(context.lang)}', size: 28, maxLines: 2)),
                  MemberAvatars(uids: trip.memberIds),
                ]),
                Text('${l10n.trips_memberCount(trip.memberIds.length)} · ${tripDateRange(trip, context.lang)}',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: AppSpacing.md),
                Wrap(spacing: AppSpacing.sm, children: [
                  for (var d = 0; d < trip.dayCount; d++)
                    ChoiceChip(
                      label: Text('${d + 1}'),
                      selected: d == _day,
                      onSelected: (_) => setState(() => _day = d),
                    ),
                ]),
                const SizedBox(height: AppSpacing.md),
                if (_busy) ...[
                  const LinearProgressIndicator(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    child: Text(l10n.trips_planningHint, style: Theme.of(context).textTheme.bodySmall),
                  ),
                ],
                if (day.isEmpty) EmptyState(message: l10n.trips_noStops, icon: Icons.map_outlined),
                for (var i = 0; i < day.length; i++) ...[
                  if (i > 0 && day[i].walkMinFromPrev != null) WalkConnector(minutes: day[i].walkMinFromPrev!),
                  _TimelineRow(
                    stop: day[i],
                    place: live.places[day[i].placeId],
                    onTap: () => context.push(AppRoutes.place(day[i].placeId)),
                    onRebuild: live.canEdit && !_busy && i < day.length - 1 ? () => _rebuildFrom(live, day[i]) : null,
                  ),
                ],
              ]),
            ),
          ]),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: live.canEdit && day.isNotEmpty && !_busy ? () => _rebuildFrom(live, day.first) : null,
                    child: Text(l10n.trips_rebuildFromHere, textAlign: TextAlign.center),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton(
                    onPressed: () => context.push(AppRoutes.tripInvite(widget.tripId)),
                    child: Text(l10n.trips_invite),
                  ),
                ),
              ]),
            ),
          ),
        );
      },
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.stop, required this.place, this.onTap, this.onRebuild});
  final Stop stop;
  final Place? place;
  final VoidCallback? onTap;
  final VoidCallback? onRebuild;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 52,
            child: Text(stop.startTime ?? '', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.nileNavy)),
          ),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: AppColors.lapisBlue, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.account_balance, color: AppColors.sunGold),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(place?.name(lang) ?? stop.placeName, style: Theme.of(context).textTheme.titleSmall)),
                if (stop.isFeatured) ...[const SizedBox(width: AppSpacing.xs), const FeaturedBadge()],
              ]),
              // The AI reason (or the place's description), then practical
              // notes (taxi, heat, wait) on their own line.
              Text(
                stop.reason ?? place?.descriptionEn ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (stop.note != null && stop.note!.trim().isNotEmpty)
                Text(
                  stop.note!.trim().replaceAll('\n', ' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.lapisBlue),
                ),
            ]),
          ),
          if (onRebuild != null)
            IconButton(
              tooltip: context.l10n.trips_rebuildFromHere,
              onPressed: onRebuild,
              icon: const Icon(Icons.autorenew, color: AppColors.lapisBlue),
            ),
        ]),
      ),
    );
  }
}
