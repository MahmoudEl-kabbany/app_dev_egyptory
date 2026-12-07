import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/config/app_config.dart';
import '../../../core/models/models.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../data/trip_repository.dart';
import '../widgets/trip_widgets.dart';

/// Invite friends: big code, QR, share link. The organizer can choose the
/// access level the code grants (edit / vote / view).
class InviteScreen extends StatefulWidget {
  const InviteScreen({super.key, required this.tripId});
  final String tripId;

  @override
  State<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends State<InviteScreen> {
  MemberAccess _access = MemberAccess.vote;
  String? _code;
  bool _busy = false;

  Future<void> _selectAccess(Trip trip, MemberAccess access) async {
    setState(() {
      _access = access;
      _busy = true;
    });
    try {
      final code = await context.read<TripRepository>().inviteCodeFor(trip, access, context.read<SessionState>().uid!);
      if (mounted) setState(() => _code = code);
    } catch (e) {
      if (mounted) showErrorSnackBar(ScaffoldMessenger.of(context), e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final uid = context.watch<SessionState>().uid;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.trips_invite)),
      body: StreamBuilder<Trip?>(
        stream: context.read<TripRepository>().watchTrip(widget.tripId),
        builder: (context, snap) => asyncView(snap, (trip) {
          if (trip == null) return const EmptyState();
          final code = (_access == MemberAccess.vote ? trip.inviteCode : _code ?? trip.accessCodes[_access.name]) ?? '';
          final link = '${AppConfig.inviteScheme}://invite/$code';
          final isOrganizer = trip.isOrganizer(uid ?? '');
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              if (isOrganizer) ...[
                Text(l10n.trips_accessLabel, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                SegmentedButton<MemberAccess>(
                  segments: [
                    for (final a in [MemberAccess.edit, MemberAccess.vote, MemberAccess.view])
                      ButtonSegment(value: a, label: Text(accessLabel(context, a))),
                  ],
                  selected: {_access},
                  onSelectionChanged: _busy ? null : (s) => _selectAccess(trip, s.first),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              Center(child: Text(l10n.trips_inviteCode, style: Theme.of(context).textTheme.titleSmall)),
              Center(
                child: GestureDetector(
                  onLongPress: () => Clipboard.setData(ClipboardData(text: code)),
                  child: Text(
                    code.isEmpty ? '…' : code,
                    style: Theme.of(context).textTheme.displayMedium
                        ?.copyWith(letterSpacing: 6, color: AppColors.lapisBlue),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (code.isNotEmpty && !_busy)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: QrImageView(
                      data: link,
                      size: 220,
                      eyeStyle: const QrEyeStyle(color: AppColors.nileNavy),
                      dataModuleStyle: const QrDataModuleStyle(color: AppColors.nileNavy),
                    ),
                  ),
                )
              else
                const SizedBox(height: 240, child: LoadingView()),
              const SizedBox(height: AppSpacing.lg),
              FutureBuilder<City?>(
                future: context.read<PlacesRepository>().getCity(trip.cityId),
                builder: (context, citySnap) => FilledButton.icon(
                  onPressed: code.isEmpty
                      ? null
                      : () => SharePlus.instance.share(
                          ShareParams(
                            text: l10n.trips_shareText(citySnap.data?.name(context.lang) ?? trip.cityId, link, code),
                          ),
                        ),
                  icon: const Icon(Icons.share),
                  label: Text(l10n.trips_shareInvite),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
