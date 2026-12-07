import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../meeting_point/widgets/location_sim_sheet.dart';
import '../data/trip_repository.dart';
import '../logic/plan_timeline.dart';
import '../logic/vote_tally.dart';
import '../widgets/stop_card.dart';
import '../widgets/trip_live_builder.dart';
import '../widgets/trip_settings_sheet.dart';
import '../widgets/trip_widgets.dart';

/// The live group plan (Fig. 3). Every member sees every change instantly.
/// Editors reorder/add/remove stops, voters boost or veto, the organizer
/// locks the plan. Firestore rules enforce the same permissions.
class LivePlanScreen extends StatefulWidget {
  const LivePlanScreen({super.key, required this.tripId});
  final String tripId;

  @override
  State<LivePlanScreen> createState() => _LivePlanScreenState();
}

class _LivePlanScreenState extends State<LivePlanScreen> {
  int _day = 0;
  final Map<String, String> _names = {};

  TripRepository get _repo => context.read<TripRepository>();

  void _loadNames(List<String> uids) {
    final missing = uids.where((u) => !_names.containsKey(u)).toList();
    if (missing.isEmpty) return;
    for (final u in missing) {
      _names[u] = '…';
    }
    final db = context.read<Db>();
    for (final u in missing) {
      db.publicProfile(u).get().then((s) {
        if (mounted) setState(() => _names[u] = s.data()?.displayName ?? '?');
      });
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (mounted) showErrorSnackBar(ScaffoldMessenger.of(context), e);
    }
  }

  Future<void> _saveDay(TripLive live, List<Stop> ordered) =>
      _run(() => _repo.replaceStops(widget.tripId, _day, retime(ordered, live.places, dayIndex: _day)));

  Future<void> _vote(TripLive live, Stop s, VoteType type, StopVotes v) => _run(
    () => v.mine == type
        ? _repo.clearVote(widget.tripId, s.id, live.uid)
        : _repo.vote(widget.tripId, s.id, live.uid, type),
  );

  Future<bool> _confirm(String message) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(message),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.l10n.common_cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(ctx.l10n.trips_confirm)),
          ],
        ),
      ) ??
      false;

  Future<void> _addStop(TripLive live, List<Stop> day) async {
    final used = {for (final s in day) s.placeId};
    final candidates = live.places.values.where((p) => !used.contains(p.id)).toList()
      ..sort((a, b) => a.name(context.lang).compareTo(b.name(context.lang)));
    final place = await showModalBottomSheet<Place>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          children: [
            for (final p in candidates)
              ListTile(
                title: Text(p.name(ctx.lang)),
                subtitle: Text(p.type.name),
                trailing: p.featured ? const FeaturedBadge() : null,
                onTap: () => Navigator.pop(ctx, p),
              ),
          ],
        ),
      ),
    );
    if (place == null) return;
    await _saveDay(live, [...day, stopForPlace(place, proposedBy: live.uid, dayIndex: _day)]);
  }

  Future<void> _menu(TripLive live, String action) async {
    final l10n = context.l10n;
    final id = widget.tripId;
    switch (action) {
      case 'plan':
        context.push(AppRoutes.tripPlan(id));
      case 'invite':
        context.push(AppRoutes.tripInvite(id));
      case 'requests':
        context.push(AppRoutes.tripRequests(id));
      case 'meet':
        context.push(AppRoutes.tripMeet(id));
      case 'album':
        context.push(AppRoutes.tripAlbum(id));
      case 'settings':
        await showTripSettingsSheet(context, live.trip);
      case 'unlock':
        await _run(() => _repo.setStatus(id, TripStatus.planning));
      case 'complete':
        if (await _confirm(l10n.trips_markCompleted)) await _run(() => _repo.setStatus(id, TripStatus.completed));
      case 'leave':
        if (await _confirm(l10n.trips_leaveConfirm)) {
          await _run(() => _repo.leaveTrip(id, live.uid));
          if (mounted) context.go(AppRoutes.trips);
        }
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
        final tally = tallyVotes(live.votes, live.uid);
        return Scaffold(
          appBar: AppBar(
            title: Text(trip.title),
            actions: [
              const LocationChip(compact: true),
              MemberAvatars(uids: trip.memberIds, size: 26),
              PopupMenuButton<String>(
                onSelected: (a) => _menu(live, a),
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'plan', child: Text(l10n.trips_dayPlan)),
                  PopupMenuItem(value: 'invite', child: Text(l10n.trips_invite)),
                  if (live.isOrganizer) PopupMenuItem(value: 'requests', child: Text(l10n.trips_menuRequests)),
                  PopupMenuItem(value: 'meet', child: Text(l10n.trips_menuMeet)),
                  PopupMenuItem(value: 'album', child: Text(l10n.trips_menuAlbum)),
                  if (live.isOrganizer) PopupMenuItem(value: 'settings', child: Text(l10n.trips_settings)),
                  if (live.isOrganizer && trip.status == TripStatus.locked)
                    PopupMenuItem(value: 'unlock', child: Text(l10n.trips_unlockPlan)),
                  if (live.isOrganizer && trip.status != TripStatus.completed)
                    PopupMenuItem(value: 'complete', child: Text(l10n.trips_markCompleted)),
                  if (!live.isOrganizer) PopupMenuItem(value: 'leave', child: Text(l10n.trips_leave)),
                ],
              ),
            ],
          ),
          // The header scrolls with the stops, so a short screen or a large
          // font never squeezes the list out.
          body: _stopList(
            live,
            day,
            tally,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
                  child: Row(
                    children: [
                      Expanded(
                        child: PosterTitle('${l10n.trips_dayN(_day + 1)} · ${live.cityName(context.lang)}', size: 30, maxLines: 2),
                      ),
                      if (live.planning)
                        Pill(
                          l10n.trips_live,
                          background: AppColors.lapisBlue,
                          foreground: AppColors.white,
                          icon: Icons.circle,
                        )
                      else if (trip.status == TripStatus.locked)
                        Pill(
                          l10n.trips_locked,
                          background: AppColors.nileNavy,
                          foreground: AppColors.sunGold,
                          icon: Icons.lock,
                        ),
                    ],
                  ),
                ),
                if (trip.dayCount > 1)
                  // Sizes to the chips, so larger fonts don't clip them.
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: Row(
                      children: [
                        for (var d = 0; d < trip.dayCount; d++)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                            child: ChoiceChip(
                              label: Text(l10n.trips_dayN(d + 1)),
                              selected: d == _day,
                              onSelected: (_) => setState(() => _day = d),
                            ),
                          ),
                      ],
                    ),
                  ),
                if (trip.tasteConflicts.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                    child: Card(
                      child: ListTile(
                        leading: const Icon(Icons.groups_2_outlined, color: AppColors.lapisBlue),
                        title: Text(l10n.trips_conflicts(trip.tasteConflicts.length)),
                        subtitle: Text(trip.tasteConflicts.join(' · ')),
                      ),
                    ),
                  ),
                if (trip.status == TripStatus.completed)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Card(
                      color: AppColors.goldTint,
                      child: ListTile(
                        leading: const Icon(Icons.star_rounded, color: AppColors.sunGold),
                        title: Text(l10n.trips_completedBanner),
                        trailing: TextButton(
                          onPressed: () => context.push(AppRoutes.tripFeedback(widget.tripId)),
                          child: Text(l10n.trips_rateTrip),
                        ),
                      ),
                    ),
                  ),
                if (!live.canVote && live.planning)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: Text(l10n.trips_viewOnly, style: Theme.of(context).textTheme.bodySmall),
                  ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  if (live.canEdit)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _addStop(live, day),
                        icon: const Icon(Icons.add_location_alt_outlined),
                        label: Text(l10n.trips_addStop),
                      ),
                    ),
                  if (live.canEdit && live.isOrganizer) const SizedBox(width: AppSpacing.sm),
                  if (live.isOrganizer && live.planning)
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.nileNavy,
                          foregroundColor: AppColors.white,
                        ),
                        onPressed: () async {
                          if (await _confirm(l10n.trips_lockConfirm)) await _run(() => _repo.lockPlan(widget.tripId));
                        },
                        icon: const Icon(Icons.lock_outline),
                        label: Text(l10n.trips_lockPlan),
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

  Widget _stopList(TripLive live, List<Stop> day, Map<String, StopVotes> tally, Widget header) {
    if (day.isEmpty) {
      return ListView(
        children: [
          header,
          // A city the planner has no places for (yet) explains itself.
          EmptyState(
            message: live.places.isEmpty ? context.l10n.trips_noPlacesCity : context.l10n.trips_noStops,
            icon: Icons.map_outlined,
          ),
        ],
      );
    }

    Widget card(Stop s, int index) {
      final v = tally[s.id] ?? StopVotes.empty;
      return Padding(
        key: ValueKey(s.id),
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: Column(
          children: [
            if (s.walkMinFromPrev != null && index > 0) WalkConnector(minutes: s.walkMinFromPrev!),
            StopCard(
              stop: s,
              votes: v,
              proposerName: s.proposedBy == 'ai' ? null : (_names[s.proposedBy] ?? '…'),
              onTap: () => context.push(AppRoutes.place(s.placeId)),
              onBoost: live.canVote ? () => _vote(live, s, VoteType.boost, v) : null,
              onVeto: live.canVote ? () => _vote(live, s, VoteType.veto, v) : null,
              onRemove: live.canEdit ? () => _saveDay(live, [...day]..removeWhere((x) => x.id == s.id)) : null,
              dragHandle: live.canEdit
                  ? ReorderableDragStartListener(index: index, child: const Icon(Icons.drag_indicator))
                  : null,
            ),
          ],
        ),
      );
    }

    if (!live.canEdit) {
      return ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        children: [
          header,
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < day.length; i++) card(day[i], i),
        ],
      );
    }
    return ReorderableListView.builder(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      header: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: header,
      ),
      buildDefaultDragHandles: false,
      itemCount: day.length,
      itemBuilder: (_, i) => card(day[i], i),
      onReorderItem: (from, to) {
        // `to` is already adjusted for the removed item.
        final list = [...day];
        final item = list.removeAt(from);
        list.insert(to, item);
        _saveDay(live, list);
      },
    );
  }
}
