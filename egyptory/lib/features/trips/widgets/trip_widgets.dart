import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/widgets/place_photo.dart' show placePhotoAsset;
import '../../profile/data/profile_repository.dart';
import '../../profile/widgets/profile_avatar.dart';
import '../data/trip_repository.dart';
import '../logic/taste_catalog.dart';
import 'place_art.dart';

/// Formats a trip's date range, e.g. "Sat 21 Dec – Mon 23 Dec".
String tripDateRange(Trip t, String lang) {
  final f = DateFormat('EEE d MMM', lang);
  return t.dayCount <= 1 ? f.format(t.startDate) : '${f.format(t.startDate)} – ${f.format(t.endDate)}';
}

const _maxVisibleMembers = 4;

/// Overlapping avatars of trip members, read from their public profiles.
class MemberAvatars extends StatefulWidget {
  const MemberAvatars({super.key, required this.uids, this.size = 28});
  final List<String> uids;
  final double size;

  @override
  State<MemberAvatars> createState() => _MemberAvatarsState();
}

class _MemberAvatarsState extends State<MemberAvatars> {
  final _profiles = <String, PublicProfile?>{};
  final _subscriptions = <String, StreamSubscription<PublicProfile?>>{};

  @override
  void initState() {
    super.initState();
    _syncProfiles();
  }

  void _syncProfiles() {
    final visible = widget.uids.take(_maxVisibleMembers).where((uid) => uid.isNotEmpty).toSet();
    _subscriptions.removeWhere((uid, subscription) {
      if (visible.contains(uid)) return false;
      unawaited(subscription.cancel());
      _profiles.remove(uid);
      return true;
    });
    if (visible.isEmpty) return;
    final profiles = context.read<ProfileRepository>();
    for (final uid in visible.difference(_subscriptions.keys.toSet())) {
      _subscriptions[uid] = profiles.watchPublicProfile(uid).listen((profile) {
        if (mounted) setState(() => _profiles[uid] = profile);
      }, onError: (Object error) {
        debugPrint('Unable to load trip card member profile: $error');
      });
    }
  }

  @override
  void didUpdateWidget(MemberAvatars old) {
    super.didUpdateWidget(old);
    _syncProfiles();
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions.values) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MemberAvatarStack(
    uids: widget.uids,
    profiles: _profiles,
    size: widget.size,
  );
}

/// Trip member avatars when the caller already watches the public profiles.
class MemberAvatarStack extends StatelessWidget {
  const MemberAvatarStack({super.key, required this.uids, required this.profiles, required this.size});

  final List<String> uids;
  final Map<String, PublicProfile?> profiles;
  final double size;

  @override
  Widget build(BuildContext context) {
    final self = context.watch<SessionState?>()?.user;
    return AvatarStack(
      names: [
        for (final uid in uids)
          (uid == self?.uid ? self?.displayName : profiles[uid]?.displayName) ?? '?',
      ],
      photoUrls: [
        for (final uid in uids)
          (uid == self?.uid ? self?.photoUrl : null) ?? profiles[uid]?.photoUrl,
      ],
      onAvatarTap: (index) => profileTap(context, uids[index]),
      size: size,
      max: _maxVisibleMembers,
    );
  }
}

/// Cover photo of a trip: the photo of the first stop in the plan that has
/// one, else the city's cover photo ([imageForCity]), else null (the caller
/// shows the poster scene). Loads the stops once, so a card never flickers.
class TripCover extends StatefulWidget {
  const TripCover({super.key, required this.trip, required this.builder});
  final Trip trip;
  final Widget Function(BuildContext context, ImageProvider? image) builder;

  @override
  State<TripCover> createState() => _TripCoverState();
}

class _TripCoverState extends State<TripCover> {
  late final Stream<List<Stop>> _stops = context.read<TripRepository>().watchStops(widget.trip.id);

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Stop>>(
    stream: _stops,
    builder: (context, snap) {
      final stops = [...?snap.data]
        ..sort((a, b) => a.dayIndex != b.dayIndex ? a.dayIndex - b.dayIndex : a.order - b.order);
      final first = stops.where((s) => placePhotoAsset(s.placeId) != null).firstOrNull;
      final asset = first == null ? null : placePhotoAsset(first.placeId, card: true);
      return widget.builder(context, asset != null ? AssetImage(asset) : imageForCity(widget.trip.cityId));
    },
  );
}

/// Card in "Your trips": the city's poster with the trip's status, and a
/// navy footer with title, dates and members (same postcard look as the
/// live plan).
class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.trip, required this.cityName, this.onTap});
  final Trip trip;
  final String cityName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = switch (trip.status) {
      TripStatus.planning => Pill(
        l10n.trips_live.toUpperCase(),
        background: AppColors.lapisBlue,
        foreground: AppColors.white,
      ),
      TripStatus.locked => Pill(
        l10n.trips_locked,
        background: AppColors.nileNavy,
        foreground: AppColors.sunGold,
        icon: Icons.lock,
      ),
      TripStatus.active => Pill(l10n.trips_live.toUpperCase(), icon: Icons.circle),
      TripStatus.completed => Pill(l10n.trips_completedShort, background: AppColors.white, icon: Icons.check),
    };
    return TripCover(
      trip: trip,
      builder: (context, image) => PosterCard(
        height: 150,
        image: image,
        art: artForCity(trip.cityId),
        onTap: onTap,
        semanticLabel: trip.title,
        topStart: status,
        topEnd: trip.isPublic ? Pill(l10n.trips_public, background: AppColors.goldTint, icon: Icons.public) : null,
        footer: PosterCardFooter(
          title: trip.title,
          subtitle: '$cityName · ${tripDateRange(trip, context.lang)} · ${l10n.trips_dayCount(trip.dayCount)}',
          trailing: MemberAvatars(uids: trip.memberIds),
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
          label: t.label,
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
Future<List<String>?> showTastePickerSheet(
  BuildContext context, {
  Set<String> initial = const {},
  String? confirmLabel,
}) {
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
