import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../planner/planner_service.dart';
import '../data/trip_repository.dart';
import '../logic/plan_timeline.dart';
import '../widgets/place_art.dart';
import '../widgets/stop_card.dart';
import '../widgets/trip_live_builder.dart';

/// The ordered day plan (Timeline wireframe, Fig. 4): the city poster, a
/// timeline per day with walking or taxi minutes, "Rebuild from here" for
/// editors, and "Invite friends".
class DayPlanScreen extends StatefulWidget {
  const DayPlanScreen({super.key, required this.tripId});
  final String tripId;

  @override
  State<DayPlanScreen> createState() => _DayPlanScreenState();
}

class _DayPlanScreenState extends State<DayPlanScreen> {
  int _day = 0;
  bool _busy = false;
  final Map<String, String> _names = {};

  void _loadNames(List<String> uids) {
    final db = context.read<Db>();
    for (final u in uids.where((u) => !_names.containsKey(u))) {
      _names[u] = '…';
      db.publicProfile(u).get().then((s) {
        if (mounted) setState(() => _names[u] = s.data()?.displayName ?? '?');
      });
    }
  }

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
      final otherDays = {
        for (final s in live.stops)
          if (s.dayIndex != _day) s.placeId,
      };
      final generated = await planner.generatePlan(
        PlanRequest(
          trip: live.trip,
          dayIndex: _day,
          memberTastes: live.memberTastes,
          startAfter: from,
          avoidPlaceIds: [...keptPlaces, ...otherDays],
        ),
      );
      // Safety net in case a place slips through.
      final rest = generated.where((s) => !keptPlaces.contains(s.placeId)).toList();
      await repo.replaceStops(widget.tripId, _day, reorderOnly([...kept, ...rest], dayIndex: _day), editedBy: live.uid);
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
        _loadNames(live.trip.memberIds);
        final trip = live.trip;
        if (_day >= trip.dayCount) _day = 0;
        final day = live.stopsOfDay(_day);
        final text = Theme.of(context).textTheme;
        final city = live.cityName(context.lang);
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: PosterHeader(
                  title: city,
                  height: 230,
                  titleSize: 72,
                  art: artForCity(trip.cityId),
                  leading: const SafeArea(child: BackCircleButton()),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.md),
                sliver: SliverList.list(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              PosterTitle(l10n.trips_daysInCity(trip.dayCount, city), size: 34, maxLines: 2),
                              Text(
                                '${l10n.trips_memberCount(trip.memberIds.length)} · ${l10n.trips_aiOrdered}',
                                style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        AvatarStack(names: [for (final u in trip.memberIds) _names[u] ?? '?'], size: 36),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (trip.dayCount > 1) ...[
                      DayCircles(
                        count: trip.dayCount,
                        selected: _day + 1,
                        onChanged: (d) => setState(() => _day = d - 1),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    if (_busy) ...[
                      const LinearProgressIndicator(),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                        child: Text(l10n.trips_planningHint, style: text.bodySmall),
                      ),
                    ],
                    if (day.isEmpty)
                      EmptyState(
                        message: live.places.isEmpty ? l10n.trips_noPlacesCity : l10n.trips_noStops,
                        icon: Icons.map_outlined,
                      ),
                    for (var i = 0; i < day.length; i++) ...[
                      if (i > 0 && day[i].walkMinFromPrev != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: _TimelineRow.thumbStart),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: WalkConnector(
                              minutes: day[i].walkMinFromPrev!,
                              taxi: isTaxiLeg(
                                live.places[day[i - 1].placeId],
                                live.places[day[i].placeId],
                                day[i].walkMinFromPrev,
                              ),
                            ),
                          ),
                        ),
                      _TimelineRow(
                        stop: day[i],
                        place: live.places[day[i].placeId],
                        onTap: () => context.push(AppRoutes.place(day[i].placeId)),
                        onRebuild: live.canEdit && !_busy && i < day.length - 1
                            ? () => _rebuildFrom(live, day[i])
                            : null,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      l10n.trips_rebuildFromHere,
                      size: AppButtonSize.medium, // both labels fit on 360-400px phones
                      variant: AppButtonVariant.outline,
                      onPressed: live.canEdit && day.isNotEmpty && !_busy ? () => _rebuildFrom(live, day.first) : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppButton(
                      l10n.trips_invite,
                      size: AppButtonSize.medium, // both labels fit on 360-400px phones
                      onPressed: () => context.push(AppRoutes.tripInvite(widget.tripId)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// One timeline row: time, the place's poster thumbnail, its name, the AI
/// reason (or the place description) and any practical note.
class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.stop, required this.place, this.onTap, this.onRebuild});
  final Stop stop;
  final Place? place;
  final VoidCallback? onTap;
  final VoidCallback? onRebuild;

  static const double timeWidth = 64;
  static const double thumbSize = 68;

  /// Where the thumbnail starts, so the walk pill lines up under it.
  static const double thumbStart = timeWidth;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final note = stop.note?.trim();
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            SizedBox(
              width: timeWidth,
              child: Text(stop.startTime ?? '', style: text.titleMedium),
            ),
            PosterThumb(size: thumbSize, image: imageForPlace(place), art: artForPlace(place)),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(child: Text(place?.name(context.lang) ?? stop.placeName, style: text.titleLarge)),
                      if (stop.isFeatured) ...[const SizedBox(width: AppSpacing.xs), const FeaturedBadge()],
                    ],
                  ),
                  // The AI reason (or the place's description), then practical
                  // notes (taxi, heat, wait) on their own line.
                  Text(
                    stop.reason ?? place?.descriptionEn ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
                  ),
                  if (note != null && note.isNotEmpty)
                    Text(
                      note.replaceAll('\n', ' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: AppColors.lapisBlue),
                    ),
                ],
              ),
            ),
            if (onRebuild != null)
              IconButton(
                tooltip: context.l10n.trips_rebuildFromHere,
                onPressed: onRebuild,
                icon: const Icon(Icons.autorenew, color: AppColors.lapisBlue),
              ),
          ],
        ),
      ),
    );
  }
}
