import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../planner/planner_service.dart';
import '../data/trip_repository.dart';
import '../widgets/place_art.dart';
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
      showErrorSnackBar(messenger, e);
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
          final text = Theme.of(context).textTheme;
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.lg),
            children: [
              PosterTitle(l10n.trips_youreInvited, size: 46, maxLines: 2),
              const SizedBox(height: AppSpacing.md),
              // The preview only exists when the trip is readable (public, or
              // you're already in it); private trips show just the code card.
              if (trip != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.poster),
                  child: PosterHeader(
                    title: trip.title,
                    subtitle: '${tripDateRange(trip, context.lang)} · ${l10n.trips_dayCount(trip.dayCount)}',
                    art: artForCity(trip.cityId),
                    height: 180,
                    titleSize: 40,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              AppCard(
                tone: AppCardTone.soft,
                child: Row(children: [
                  const Icon(Icons.how_to_reg_outlined, color: AppColors.lapisBlue),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l10n.trips_joinedAs(accessLabel(context, invite.access)), style: text.titleMedium),
                      Text('${l10n.trips_inviteCode}: ${invite.code}', style: text.bodySmall),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (alreadyIn) ...[
                InfoBanner(text: l10n.trips_alreadyMember, icon: Icons.check_circle_outline),
                const SizedBox(height: AppSpacing.md),
                AppButton(l10n.trips_openTrip, onPressed: () => context.pushReplacement(AppRoutes.trip(trip.id))),
              ] else
                AppButton(l10n.trips_join, loading: _busy, onPressed: () => _join(invite)),
            ],
          );
        }),
      ),
    );
  }
}
