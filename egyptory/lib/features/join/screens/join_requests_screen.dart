import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../planner/planner_service.dart';
import '../../profile/widgets/profile_card.dart';
import '../../trips/data/trip_repository.dart';
import '../../trips/logic/taste_catalog.dart';
import '../../trips/widgets/trip_settings_sheet.dart';
import '../data/join_request_repository.dart';
import '../widgets/plan_match_card.dart';

/// Organizer's inbox of join requests (Fig. 8): Magdy's ProfileCard with the
/// match %, the requester's tastes, and Accept / Reject. Accepting adds the
/// member and re-merges the group's tastes.
class JoinRequestsScreen extends StatefulWidget {
  const JoinRequestsScreen({super.key, required this.tripId});
  final String tripId;

  @override
  State<JoinRequestsScreen> createState() => _JoinRequestsScreenState();
}

class _JoinRequestsScreenState extends State<JoinRequestsScreen> {
  final _busy = <String>{};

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
      appBar: AppBar(title: Text(l10n.join_requestsTitle)),
      body: StreamBuilder<Trip?>(
        stream: context.read<TripRepository>().watchTrip(widget.tripId),
        builder: (context, tripSnap) => asyncView(tripSnap, (trip) {
          if (trip == null) return const EmptyState(icon: Icons.route_outlined);
          return StreamBuilder<List<JoinRequest>>(
            stream: context.read<JoinRequestRepository>().watchPending(widget.tripId),
            builder: (context, snap) => asyncView(snap, (requests) => ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    _header(context, trip),
                    const SizedBox(height: AppSpacing.md),
                    if (requests.isEmpty) EmptyState(message: l10n.join_noRequests, icon: Icons.inbox_outlined),
                    for (final r in requests) _requestTile(context, r),
                  ],
                )),
          );
        }),
      ),
    );
  }

  Widget _header(BuildContext context, Trip trip) {
    final l10n = context.l10n;
    final limits = limitLabels(context, trip);
    final text = Theme.of(context).textTheme;
    return Card(
      color: trip.isPublic ? AppColors.lapisTint : AppColors.goldTint,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.sm, AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(trip.isPublic ? Icons.public : Icons.lock_outline, color: AppColors.nileNavy),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(trip.isPublic ? l10n.join_whoCanRequest : l10n.trips_public, style: text.titleSmall)),
            ]),
            const SizedBox(height: AppSpacing.xs),
            Text(trip.isPublic ? (limits.isEmpty ? l10n.join_everyone : limits.join(' · ')) : l10n.join_privateHint),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: () => showTripSettingsSheet(context, trip),
                icon: const Icon(Icons.tune, size: 18),
                label: Text(l10n.trips_settings),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _requestTile(BuildContext context, JoinRequest r) {
    final l10n = context.l10n;
    final busy = _busy.contains(r.requesterId);
    final text = Theme.of(context).textTheme;
    return Padding(
      key: ValueKey(r.requesterId),
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileCard(
            uid: r.requesterId,
            trailing: r.matchScore == null
                ? null
                // capped so a long name + large font never overflow the card
                : ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 110),
                    child: Pill(l10n.join_match((r.matchScore! * 100).round()),
                        background: AppColors.lapisBlue, foreground: AppColors.white),
                  ),
          ),
          if (r.tastes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              child: Text(r.tastes.map((t) => TasteCatalog.label(t, context.lang)).join(' · '), style: text.bodySmall),
            ),
          if (r.matchReason != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text(r.matchReason!, style: text.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
            ),
          if (r.message != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              child: Text('“${r.message}”'),
            ),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: busy ? null : () => _decide(r, accept: false),
                child: Text(l10n.join_reject),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: FilledButton(
                onPressed: busy ? null : () => _decide(r, accept: true),
                child: Text(l10n.join_accept),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}
