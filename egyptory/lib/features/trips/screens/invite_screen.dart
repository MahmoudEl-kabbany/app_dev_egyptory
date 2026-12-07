import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/config/app_config.dart';
import '../../../core/models/models.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../data/trip_repository.dart';
import '../widgets/trip_widgets.dart';

/// Invite friends (same visual language as the wireframes): big code, QR,
/// share link. The organizer can choose the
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

  void _copy(String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.trips_copied)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final uid = context.watch<SessionState>().uid;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(),
      body: StreamBuilder<Trip?>(
        stream: context.read<TripRepository>().watchTrip(widget.tripId),
        builder: (context, snap) => asyncView(snap, (trip) {
          if (trip == null) return const EmptyState();
          final code = (_access == MemberAccess.vote ? trip.inviteCode : _code ?? trip.accessCodes[_access.name]) ?? '';
          final link = '${AppConfig.inviteScheme}://invite/$code';
          final isOrganizer = trip.isOrganizer(uid ?? '');
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.lg),
            children: [
              PosterTitle(l10n.trips_invite, size: 46, maxLines: 2),
              Text(trip.title, style: text.bodyMedium?.copyWith(color: AppColors.inkMuted)),
              if (isOrganizer) ...[
                SectionTitle(l10n.trips_accessLabel),
                // Scales down instead of overflowing with long labels / big text.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: SegmentedPill<MemberAccess>(
                    background: AppColors.skyTint,
                    items: [
                      for (final a in [MemberAccess.edit, MemberAccess.vote, MemberAccess.view])
                        SegmentedItem(value: a, label: accessLabel(context, a)),
                    ],
                    value: _access,
                    onChanged: (a) {
                      if (!_busy && a != _access) _selectAccess(trip, a);
                    },
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              AppCard(
                tone: AppCardTone.soft,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppTextStyles.upper(context.lang, l10n.trips_inviteCode),
                            style: AppTextStyles.label(context.lang),
                          ),
                          Text(
                            code.isEmpty ? '…' : code,
                            style: text.displaySmall?.copyWith(letterSpacing: 6, color: AppColors.lapisBlue),
                          ),
                        ],
                      ),
                    ),
                    CircleIconButton(
                      icon: Icons.copy_rounded,
                      semanticLabel: l10n.trips_copyCode,
                      onPressed: code.isEmpty ? null : () => _copy(code),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Center(
                  child: code.isNotEmpty && !_busy
                      ? QrImageView(
                          data: link,
                          size: 220,
                          eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.nileNavy),
                          dataModuleStyle: const QrDataModuleStyle(color: AppColors.nileNavy),
                        )
                      : const SizedBox(height: 220, child: LoadingView()),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.trips_inviteHint, textAlign: TextAlign.center, style: text.bodySmall),
              const SizedBox(height: AppSpacing.lg),
              FutureBuilder<City?>(
                future: context.read<PlacesRepository>().getCity(trip.cityId),
                builder: (context, citySnap) => AppButton(
                  l10n.trips_shareInvite,
                  icon: Icons.share_rounded,
                  onPressed: code.isEmpty
                      ? null
                      : () => SharePlus.instance.share(
                          ShareParams(
                            text: l10n.trips_shareText(citySnap.data?.name(context.lang) ?? trip.cityId, link, code),
                          ),
                        ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
