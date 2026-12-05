import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../logic/taste_catalog.dart';

/// Formats a trip's date range, e.g. "Sat 21 Dec – Mon 23 Dec".
String tripDateRange(Trip t, String lang) {
  final f = DateFormat('EEE d MMM', lang);
  return t.dayCount <= 1 ? f.format(t.startDate) : '${f.format(t.startDate)} – ${f.format(t.endDate)}';
}

/// Overlapping initials of trip members, read from their public profiles.
class MemberAvatars extends StatefulWidget {
  const MemberAvatars({super.key, required this.uids, this.size = 28});
  final List<String> uids;
  final double size;

  @override
  State<MemberAvatars> createState() => _MemberAvatarsState();
}

class _MemberAvatarsState extends State<MemberAvatars> {
  late Future<List<String>> _names = _load();

  Future<List<String>> _load() {
    final db = context.read<Db>();
    return Future.wait(widget.uids.map((u) async => (await db.publicProfile(u).get()).data()?.displayName ?? '?'));
  }

  @override
  void didUpdateWidget(MemberAvatars old) {
    super.didUpdateWidget(old);
    if (old.uids.join(',') != widget.uids.join(',')) _names = _load();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<String>>(
        future: _names,
        builder: (context, snap) =>
            AvatarStack(names: snap.data ?? List.filled(widget.uids.length, '?'), size: widget.size),
      );
}

/// Card in "Your trips".
class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.trip, required this.cityName, this.onTap});
  final Trip trip;
  final String cityName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = switch (trip.status) {
      TripStatus.planning => null,
      TripStatus.locked => const Pill('Locked', background: AppColors.nileNavy, foreground: AppColors.sunGold, icon: Icons.lock),
      TripStatus.active => const Pill('Live', icon: Icons.circle),
      TripStatus.completed => const Pill('Done', background: AppColors.lapisTint, icon: Icons.check),
    };
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PosterHeader(title: cityName, height: 110),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(trip.title, style: Theme.of(context).textTheme.titleMedium),
                        Text('${tripDateRange(trip, context.lang)} · ${l10n.trips_dayCount(trip.dayCount)}',
                            style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(spacing: AppSpacing.xs, children: [
                          ?status,
                          if (trip.isPublic) const Pill('Public', background: AppColors.goldTint, icon: Icons.public),
                        ]),
                      ],
                    ),
                  ),
                  MemberAvatars(uids: trip.memberIds),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Multi-select taste chips from [TasteCatalog].
class TastePicker extends StatelessWidget {
  const TastePicker({super.key, required this.selected, required this.onChanged});
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          for (final t in TasteCatalog.all)
            TagChip(
              label: t.label(context.lang),
              selected: selected.contains(t.id),
              onTap: () {
                final next = {...selected};
                next.contains(t.id) ? next.remove(t.id) : next.add(t.id);
                onChanged(next);
              },
            ),
        ],
      );
}

/// Bottom sheet that asks for tastes; returns null if dismissed.
Future<List<String>?> showTastePickerSheet(BuildContext context, {Set<String> initial = const {}, String? confirmLabel}) {
  var selected = {...initial};
  return showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PosterTitle(ctx.l10n.trips_pickTastes, size: 28),
              const SizedBox(height: AppSpacing.md),
              TastePicker(selected: selected, onChanged: (s) => setState(() => selected = s)),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, selected.toList()),
                child: Text(confirmLabel ?? ctx.l10n.trips_join),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

String accessLabel(BuildContext context, MemberAccess a) => switch (a) {
      MemberAccess.edit || MemberAccess.organizer => context.l10n.trips_accessEdit,
      MemberAccess.vote => context.l10n.trips_accessVote,
      MemberAccess.view => context.l10n.trips_accessView,
    };
