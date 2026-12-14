import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../meeting_point/widgets/location_sim_sheet.dart';
import '../data/trip_repository.dart';
import '../logic/group_match.dart';
import '../logic/plan_timeline.dart';
import '../logic/vote_tally.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/place_art.dart';
import '../widgets/stop_card.dart';
import '../widgets/trip_live_builder.dart';
import '../widgets/trip_settings_sheet.dart';
import '../widgets/trip_widgets.dart';

/// The live group plan (GroupPlan wireframe, Fig. 3). Every member sees every
/// change instantly.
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
  final Map<String, PublicProfile?> _profiles = {};
  final List<StreamSubscription<PublicProfile?>> _profileSubscriptions = [];

  TripRepository get _repo => context.read<TripRepository>();

  void _loadProfiles(List<String> uids) {
    final db = context.read<Db>();
    for (final uid in uids.where((uid) => !_profiles.containsKey(uid))) {
      _profiles[uid] = null;
      _profileSubscriptions.add(
        db.publicProfile(uid).snapshots().map((snapshot) => snapshot.data()).listen((profile) {
          if (mounted) setState(() => _profiles[uid] = profile);
        }, onError: (Object error) {
          debugPrint('Unable to load trip member profile: $error');
        }),
      );
    }
  }

  @override
  void dispose() {
    for (final subscription in _profileSubscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (mounted) showErrorSnackBar(ScaffoldMessenger.of(context), e);
    }
  }

  Future<void> _saveDay(TripLive live, List<Stop> ordered) => _run(
    () => _repo.replaceStops(widget.tripId, _day, retime(ordered, live.places, dayIndex: _day), editedBy: live.uid),
  );

  Future<void> _vote(TripLive live, Stop s, VoteType type, StopVotes v) => _run(
    () => v.mine == type
        ? _repo.clearVote(widget.tripId, s.id, live.uid)
        : _repo.vote(widget.tripId, s.id, live.uid, type),
  );

  Future<void> _addStop(TripLive live, List<Stop> day) async {
    final used = {for (final s in day) s.placeId};
    final hideFeatured = live.trip.noFeatured || context.read<SessionState>().isPremium;
    final candidates = live.places.values.where((p) => !used.contains(p.id) && (!hideFeatured || !p.featured)).toList()
      ..sort((a, b) => a.name(context.lang).compareTo(b.name(context.lang)));
    final place = await showModalBottomSheet<Place>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.lg),
          children: [
            PosterTitle(ctx.l10n.trips_addStop, size: 30),
            const SizedBox(height: AppSpacing.sm),
            for (final p in candidates)
              InkWell(
                borderRadius: BorderRadius.circular(AppRadius.card),
                onTap: () => Navigator.pop(ctx, p),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Row(
                    children: [
                      PosterThumb(size: 46, image: imageForPlace(p), art: artForPlace(p)),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name(ctx.lang), style: Theme.of(ctx).textTheme.titleMedium),
                            Text(durationLabel(p.avgVisitMin), style: Theme.of(ctx).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      if (p.featured) const FeaturedBadge(),
                    ],
                  ),
                ),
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
        final ok = await confirmAction(
          context,
          title: l10n.trips_completeTitle,
          message: l10n.trips_completeConfirm,
          confirmLabel: l10n.trips_complete,
          icon: Icons.flag_rounded,
        );
        if (ok) await _run(() => _repo.setStatus(id, TripStatus.completed));
      case 'leave':
        final ok = await confirmAction(
          context,
          title: l10n.trips_leaveTitle,
          message: l10n.trips_leaveConfirm,
          confirmLabel: l10n.trips_leave,
          icon: Icons.logout_rounded,
          destructive: true,
        );
        if (ok) {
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
        _loadProfiles(live.trip.memberIds);
        final trip = live.trip;
        if (_day >= trip.dayCount) _day = 0;
        final day = live.stopsOfDay(_day);
        final tally = tallyVotes(live.votes, live.uid);
        return Scaffold(
          appBar: AppBar(
            actions: [
              const LocationChip(compact: true),
              PopupMenuButton<String>(
                tooltip: l10n.trips_moreActions,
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
          body: _stopList(live, day, tally, _header(live, day)),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.md),
              child: Row(
                children: [
                  if (live.isOrganizer && live.planning) ...[
                    Expanded(
                      child: AppButton(
                        l10n.trips_lockPlan,
                        variant: AppButtonVariant.navy,
                        onPressed: () async {
                          final ok = await confirmAction(
                            context,
                            title: l10n.trips_lockTitle,
                            message: l10n.trips_lockConfirm,
                            confirmLabel: l10n.trips_lock,
                            icon: Icons.lock_rounded,
                          );
                          if (ok) await _run(() => _repo.lockPlan(widget.tripId));
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ] else
                    const Spacer(),
                  CircleIconButton(
                    icon: Icons.view_timeline_outlined,
                    size: 54,
                    background: AppColors.sunGold,
                    foreground: AppColors.nileNavy,
                    semanticLabel: l10n.trips_openTimeline,
                    onPressed: () => context.push(AppRoutes.tripPlan(widget.tripId)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// "DAY 2 · LUXOR", LIVE, avatars, day circles, the group-match card and
  /// status banners.
  Widget _header(TripLive live, List<Stop> day) {
    final l10n = context.l10n;
    final trip = live.trip;
    final text = Theme.of(context).textTheme;
    final match = groupMatchPercent(live.memberTastes, [for (final s in day) live.places[s.placeId]]);
    final conflicts = trip.tasteConflicts;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PosterTitle('${l10n.trips_dayN(_day + 1)} · ${live.cityName(context.lang)}', size: 46, maxLines: 2),
                    Text(
                      '${tripDateRange(trip, context.lang)} · ${l10n.trips_memberCount(trip.memberIds.length)}',
                      style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: live.planning
                    ? Pill(l10n.trips_live.toUpperCase(), background: AppColors.lapisBlue, foreground: AppColors.white)
                    : trip.status == TripStatus.locked
                    ? Pill(
                        l10n.trips_locked,
                        background: AppColors.nileNavy,
                        foreground: AppColors.sunGold,
                        icon: Icons.lock,
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(width: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: AvatarStack(
                  names: [for (final uid in trip.memberIds) _profiles[uid]?.displayName ?? '?'],
                  photoUrls: [for (final uid in trip.memberIds) _profiles[uid]?.photoUrl],
                  size: 36,
                ),
              ),
            ],
          ),
          if (trip.dayCount > 1) ...[
            const SizedBox(height: AppSpacing.md),
            DayCircles(count: trip.dayCount, selected: _day + 1, onChanged: (d) => setState(() => _day = d - 1)),
          ],
          if (match != null || conflicts.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            AppCard(
              tone: AppCardTone.soft,
              child: Row(
                children: [
                  if (match != null) ...[
                    MatchBadge(percent: match, style: MatchBadgeStyle.circle),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          conflicts.isEmpty ? l10n.trips_groupMatch : l10n.trips_conflicts(conflicts.length),
                          style: text.titleMedium,
                        ),
                        Text(
                          conflicts.isEmpty ? l10n.trips_groupHappy : conflicts.join(' · '),
                          style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
                        ),
                      ],
                    ),
                  ),
                  // Fix it: rebuild the day from the timeline (editors only).
                  if (conflicts.isNotEmpty && live.canEdit) ...[
                    const SizedBox(width: AppSpacing.sm),
                    AppButton(
                      l10n.trips_fixIt,
                      variant: AppButtonVariant.navy,
                      size: AppButtonSize.compact,
                      expand: false,
                      onPressed: () => context.push(AppRoutes.tripPlan(widget.tripId)),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (trip.status == TripStatus.completed) ...[
            const SizedBox(height: AppSpacing.md),
            AppCard(
              tone: AppCardTone.highlight,
              child: Row(
                children: [
                  const Icon(Icons.star_rounded, color: AppColors.deepGold),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(l10n.trips_completedBanner, style: text.titleSmall)),
                  AppButton(
                    l10n.trips_rateTrip,
                    variant: AppButtonVariant.outline,
                    size: AppButtonSize.compact,
                    expand: false,
                    onPressed: () => context.push(AppRoutes.tripFeedback(widget.tripId)),
                  ),
                ],
              ),
            ),
          ],
          if (!live.canVote && live.planning) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.trips_viewOnly, style: text.bodySmall),
          ],
        ],
      ),
    );
  }

  Widget _stopList(TripLive live, List<Stop> day, Map<String, StopVotes> tally, Widget header) {
    final addStop = live.canEdit
        ? Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.md),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                context.l10n.trips_addStop,
                icon: Icons.add_location_alt_outlined,
                variant: AppButtonVariant.outline,
                size: AppButtonSize.medium,
                expand: false,
                onPressed: () => _addStop(live, day),
              ),
            ),
          )
        : null;
    if (day.isEmpty) {
      return ListView(
        children: [
          header,
          // A city the planner has no places for (yet) explains itself.
          EmptyState(
            message: live.places.isEmpty ? context.l10n.trips_noPlacesCity : context.l10n.trips_noStops,
            icon: Icons.map_outlined,
          ),
          ?addStop,
        ],
      );
    }

    Widget card(Stop s, int index) {
      final v = tally[s.id] ?? StopVotes.empty;
      final booster = v.boosterUids.firstOrNull;
      return Padding(
        key: ValueKey(s.id),
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.md),
        child: StopCard(
          stop: s,
          place: live.places[s.placeId],
          votes: v,
          memberCount: live.trip.memberIds.length,
          proposerName: s.proposedBy == 'ai' ? null : (_profiles[s.proposedBy]?.displayName ?? '…'),
          boosterName: booster == null ? null : (_profiles[booster]?.displayName ?? '…'),
          onTap: () => context.push(AppRoutes.place(s.placeId)),
          onBoost: live.canVote ? () => _vote(live, s, VoteType.boost, v) : null,
          onVeto: live.canVote ? () => _vote(live, s, VoteType.veto, v) : null,
          onRemove: live.canEdit
              ? () async {
                  final ok = await confirmAction(
                    context,
                    title: context.l10n.trips_removeTitle,
                    message: context.l10n.trips_removeConfirm(s.placeName),
                    confirmLabel: context.l10n.trips_remove,
                    icon: Icons.delete_outline_rounded,
                    destructive: true,
                  );
                  if (ok) {
                    await _saveDay(live, [...day]..removeWhere((x) => x.id == s.id));
                  }
                }
              : null,
          dragHandle: live.canEdit ? ReorderableDragStartListener(index: index, child: const StopDragHandle()) : null,
        ),
      );
    }

    if (!live.canEdit) {
      return ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        children: [header, for (var i = 0; i < day.length; i++) card(day[i], i)],
      );
    }
    return ReorderableListView.builder(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      header: header,
      footer: addStop,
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
