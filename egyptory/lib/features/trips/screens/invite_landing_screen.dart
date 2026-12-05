import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../planner/planner_service.dart';
import '../data/trip_repository.dart';
import '../widgets/trip_widgets.dart';

/// The single join flow, for typed codes, scanned QR codes and
/// egyptory://invite/<code> deep links.
///
/// A private trip can't be read before joining (rules), so the preview is
/// shown only when the trip is readable (public, or you're already in it).
class InviteLandingScreen extends StatefulWidget {
  const InviteLandingScreen({super.key, required this.code});
  final String code;

  @override
  State<InviteLandingScreen> createState() => _InviteLandingScreenState();
}

class _InviteLandingScreenState extends State<InviteLandingScreen> {
  late final Future<({InviteCode? invite, Trip? trip})> _load = _fetch();
  bool _busy = false;

  Future<({InviteCode? invite, Trip? trip})> _fetch() async {
    final repo = context.read<TripRepository>();
    final invite = await repo.getInviteCode(widget.code);
    Trip? trip;
    if (invite != null) {
      try {
        trip = await repo.getTrip(invite.tripId);
      } catch (_) {
        trip = null; // private trip, not readable yet
      }
    }
    return (invite: invite, trip: trip);
  }

  Future<void> _join(InviteCode invite) async {
    if (_busy) return; // a double tap must not open two taste sheets
    setState(() => _busy = true);
    final tastes = await showTastePickerSheet(context);
    if (!mounted) return;
    if (tastes == null) {
      setState(() => _busy = false);
      return;
    }
    final repo = context.read<TripRepository>();
    final planner = context.read<PlannerService>();
    final uid = context.read<SessionState>().uid!;
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final tripId = await repo.joinByCode(uid: uid, code: invite.code, tastes: tastes);
      await repo.mergeTastes(tripId, planner.mergeTastes);
      router.pushReplacement(AppRoutes.trip(tripId));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final uid = context.watch<SessionState>().uid;
    return Scaffold(
      appBar: AppBar(),
      body: FutureBuilder(
        future: _load,
        builder: (context, snap) => asyncView(snap, (data) {
          final invite = data.invite;
          final trip = data.trip;
          if (invite == null) {
            return EmptyState(message: l10n.trips_invalidCode, icon: Icons.link_off);
          }
          final alreadyIn = trip != null && trip.memberIds.contains(uid);
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              PosterTitle(l10n.trips_youreInvited),
              const SizedBox(height: AppSpacing.md),
              if (trip != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: PosterHeader(
                    title: trip.title,
                    subtitle: '${tripDateRange(trip, context.lang)} · ${l10n.trips_dayCount(trip.dayCount)}',
                    height: 180,
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              Text(l10n.trips_joinedAs(accessLabel(context, invite.access))),
              Text('${l10n.trips_inviteCode}: ${invite.code}', style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: AppSpacing.lg),
              if (alreadyIn) ...[
                Text(l10n.trips_alreadyMember),
                const SizedBox(height: AppSpacing.sm),
                FilledButton(
                  onPressed: () => context.pushReplacement(AppRoutes.trip(trip.id)),
                  child: Text(l10n.trips_openTrip),
                ),
              ] else
                FilledButton(
                  onPressed: _busy ? null : () => _join(invite),
                  child: _busy
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(l10n.trips_join),
                ),
            ],
          );
        }),
      ),
    );
  }
}
