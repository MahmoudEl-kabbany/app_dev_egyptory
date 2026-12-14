import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../core/firestore/converters.dart';
import '../../../core/models/models.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/osrm_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/widgets/profile_avatar.dart';
import '../../trips/data/trip_repository.dart';
import '../../trips/logic/plan_timeline.dart';
import '../../trips/widgets/place_art.dart';
import '../../trips/widgets/trip_live_builder.dart';
import '../data/member_location_publisher.dart';
import '../logic/fair_point.dart';
import '../widgets/location_sim_sheet.dart';

/// Meeting point (MeetingPoint wireframe, Fig. 6). Members opt in to share their position (real GPS
/// or the demo's simulated one); everyone sees the others on the map with
/// distance and walking ETA to the meeting point. Long-press the map to set
/// the point, or let "AI fair point" pick the place nearest to the group's
/// centre (code, not a model call).
class MeetingPointScreen extends StatefulWidget {
  const MeetingPointScreen({super.key, required this.tripId});
  final String tripId;

  @override
  State<MeetingPointScreen> createState() => _MeetingPointScreenState();
}

class _Eta {
  _Eta(this.to, this.minutes, this.at);
  final LatLng to;
  final int minutes;
  final DateTime at;
}

class _MeetingPointScreenState extends State<MeetingPointScreen> {
  static const _etaRefresh = Duration(seconds: 30);
  static const _snapToPlaceMeters = 150.0;

  final _map = MapController();
  final _profiles = <String, PublicProfile?>{};
  final _profileSubscriptions = <String, StreamSubscription<PublicProfile?>>{};
  final _etas = <String, _Eta>{};
  final _etaInFlight = <String>{};
  bool _toggling = false;
  bool _resumeChecked = false;

  void _loadProfiles(List<String> uids) {
    final profiles = context.read<ProfileRepository>();
    for (final uid in uids.where((uid) => !_profileSubscriptions.containsKey(uid))) {
      _profileSubscriptions[uid] = profiles.watchPublicProfile(uid).listen((profile) {
        if (mounted) setState(() => _profiles[uid] = profile);
      }, onError: (Object error) {
        debugPrint('Unable to load meeting point member profile: $error');
      });
    }
  }

  @override
  void dispose() {
    for (final subscription in _profileSubscriptions.values) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }

  /// Walking minutes from [from] to [to]: a straight-line estimate at once,
  /// replaced by OSRM's answer, refreshed at most every 30 s per member.
  int _eta(String uid, LatLng from, LatLng to) {
    final cached = _etas[uid];
    final fresh = cached != null && cached.to == to && DateTime.now().difference(cached.at) < _etaRefresh;
    if (!fresh && !_etaInFlight.contains(uid)) {
      _etaInFlight.add(uid);
      context.read<OsrmService>().walkingMinutes(from, to).then((m) {
        if (mounted) setState(() => _etas[uid] = _Eta(to, m, DateTime.now()));
      }).catchError((Object _) {}).whenComplete(() => _etaInFlight.remove(uid));
    }
    return cached?.to == to ? cached!.minutes : Geo.walkMinutes(from, to);
  }

  Future<void> _toggleSharing(TripLive live, bool on) async {
    final publisher = context.read<MemberLocationPublisher>();
    final location = context.read<LocationService>();
    final messenger = ScaffoldMessenger.of(context);
    final denied = context.l10n.meet_permissionDenied;
    setState(() => _toggling = true);
    try {
      if (on) {
        if (!location.isSimulated && !await location.ensurePermission()) {
          messenger.showSnackBar(SnackBar(content: Text(denied)));
          return;
        }
        await publisher.start(widget.tripId, live.uid);
      } else {
        await publisher.stop(tripId: widget.tripId, uid: live.uid);
      }
    } catch (e) {
      showErrorSnackBar(messenger, e);
    } finally {
      if (mounted) setState(() => _toggling = false);
    }
  }

  /// After an app restart the member doc still says "sharing" but nothing is
  /// publishing. Resume once so the switch tells the truth.
  void _resumeIfNeeded(TripLive live) {
    if (_resumeChecked) return;
    _resumeChecked = true;
    final publisher = context.read<MemberLocationPublisher>();
    if ((live.me?.sharingLocation ?? false) && !publisher.isPublishing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => publisher.start(widget.tripId, live.uid).catchError((Object _) {}));
    }
  }

  Future<void> _setPoint(TripLive live, LatLng at, {Place? place}) async {
    final lang = context.lang;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final near = place ?? nearestPlace(at, live.places.values);
    final snapped = near != null && Geo.meters(at, latLngFromGeo(near.location)) <= _snapToPlaceMeters ? near : null;
    final point = snapped == null ? at : latLngFromGeo(snapped.location);
    try {
      await context.read<TripRepository>().setMeetingPoint(
            widget.tripId,
            MeetingPoint(
              location: geoFromLatLng(point),
              label: snapped?.name(lang) ?? l10n.meet_pinned,
              setBy: live.uid,
              placeId: snapped?.id,
            ),
          );
      _map.move(point, _map.camera.zoom);
      if (snapped != null) messenger.showSnackBar(SnackBar(content: Text(l10n.meet_fairSet(snapped.name(lang)))));
    } catch (e) {
      showErrorSnackBar(messenger, e);
    }
  }

  void _fairPoint(TripLive live, List<TripMember> sharing) {
    final fair = fairPoint([for (final m in sharing) latLngFromGeo(m.location!)], live.places.values);
    if (fair == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.meet_fairNeedOne)));
      return;
    }
    _setPoint(live, fair.point, place: fair.place);
  }

  /// "180 m" or "1.2 km".
  static String _distance(double meters) =>
      meters < 1000 ? '${(meters / 10).round() * 10} m' : '${(meters / 1000).toStringAsFixed(1)} km';

  /// Navy, lapis, gold in member order, like the wireframe's R S O.
  static const _tones = [AvatarTone.navy, AvatarTone.lapis, AvatarTone.gold];

  /// The trip day that is today, or the first day before the trip starts.
  int _todayIndex(Trip trip) {
    final d = DateUtils.dateOnly(DateTime.now()).difference(DateUtils.dateOnly(trip.startDate)).inDays;
    return d.clamp(0, trip.dayCount - 1);
  }

  /// The nearest city place to the meeting point (within 600 m) that today's
  /// plan doesn't have yet: "Souk is 200 m away. Add it to today's plan?"
  ({Place place, double meters})? _nearby(TripLive live, LatLng meetAt) {
    final today = {for (final s in live.stopsOfDay(_todayIndex(live.trip))) s.placeId};
    ({Place place, double meters})? best;
    for (final p in live.places.values) {
      if (today.contains(p.id) || p.id == live.trip.meetingPoint?.placeId) continue;
      final m = Geo.meters(meetAt, latLngFromGeo(p.location));
      if (m <= 600 && (best == null || m < best.meters)) best = (place: p, meters: m);
    }
    return best;
  }

  Future<void> _addToToday(TripLive live, Place place) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final day = _todayIndex(live.trip);
    final repo = context.read<TripRepository>();
    final name = place.name(context.lang);
    try {
      final stops = [...live.stopsOfDay(day), stopForPlace(place, proposedBy: live.uid, dayIndex: day)];
      await repo.replaceStops(widget.tripId, day, retime(stops, live.places, dayIndex: day), editedBy: live.uid);
      messenger.showSnackBar(SnackBar(content: Text(l10n.meet_added(name, day + 1))));
    } catch (e) {
      showErrorSnackBar(messenger, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TripLiveBuilder(
      tripId: widget.tripId,
      builder: (context, live) {
        _loadProfiles(live.trip.memberIds);
        _resumeIfNeeded(live);
        final sharing = live.members.where((m) => m.sharingLocation && m.location != null).toList();
        final meet = live.trip.meetingPoint;
        final meetAt = meet == null ? null : latLngFromGeo(meet.location);
        final center = meetAt ??
            (sharing.isNotEmpty ? latLngFromGeo(sharing.first.location!) : null) ??
            (live.city != null ? latLngFromGeo(live.city!.center) : LocationPresets.karnak.position);
        return Scaffold(
          body: Stack(children: [
            Positioned.fill(child: _mapView(live, sharing, meetAt, center)),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const BackCircleButton(),
                  const SizedBox(width: AppSpacing.sm),
                  // Right-aligned; the pill gets the whole row (it only shortens
                  // with "…" on very narrow screens / large text). The demo
                  // location button (debug and demo builds) sits under it.
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      _SharingPill(
                        on: live.me?.sharingLocation ?? false,
                        onTap: _toggling ? null : () => _toggleSharing(live, !(live.me?.sharingLocation ?? false)),
                      ),
                      if (LocationChip.enabled) ...[
                        const SizedBox(height: AppSpacing.sm),
                        const Material(color: AppColors.white, shape: CircleBorder(), child: LocationChip(compact: true)),
                      ],
                    ]),
                  ),
                ]),
              ),
            ),
            DraggableScrollableSheet(
              initialChildSize: 0.42,
              minChildSize: 0.18,
              maxChildSize: 0.85,
              builder: (context, scroll) => _panel(live, sharing, meet, meetAt, scroll),
            ),
          ]),
        );
      },
    );
  }

  Widget _mapView(TripLive live, List<TripMember> sharing, LatLng? meetAt, LatLng center) {
    final memberIndex = {for (var i = 0; i < live.trip.memberIds.length; i++) live.trip.memberIds[i]: i};
    return FlutterMap(
      mapController: _map,
      options: MapOptions(
        initialCenter: center,
        initialZoom: 15,
        backgroundColor: AppColors.skyTint,
        onLongPress: (_, at) => _setPoint(live, at),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.egyptory.app',
          // Light, desaturated streets in the app's sky tint (design spec).
          tileBuilder: (context, tile, _) => ColorFiltered(colorFilter: _lightMap, child: tile),
        ),
        if (meetAt != null) ...[
          PolylineLayer(polylines: [
            for (final m in sharing)
              Polyline(
                points: [latLngFromGeo(m.location!), meetAt],
                color: AppColors.nileNavy,
                strokeWidth: 2.5,
                pattern: StrokePattern.dashed(segments: const [8, 8]),
              ),
          ]),
          CircleLayer(circles: [
            CircleMarker(point: meetAt, radius: 46, color: AppColors.sunGold.withValues(alpha: 0.25)),
            CircleMarker(point: meetAt, radius: 22, color: AppColors.sunGold.withValues(alpha: 0.55)),
          ]),
        ],
        MarkerLayer(markers: [
          for (final m in sharing)
            Marker(
              point: latLngFromGeo(m.location!),
              width: 150,
              height: 44,
              // The avatar sits on the member's position; the distance to its right.
              alignment: const Alignment(0.7, 0),
              child: Row(children: [
                ProfileAvatar(
                  uid: m.uid,
                  name: _profiles[m.uid]?.displayName ?? '?',
                  photoUrl: _profiles[m.uid]?.photoUrl,
                  size: 38,
                  tone: _tones[(memberIndex[m.uid] ?? 0) % 3],
                ),
                if (meetAt != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Pill(
                      _distance(Geo.meters(latLngFromGeo(m.location!), meetAt)),
                      background: AppColors.white,
                      dense: true,
                    ),
                  ),
                ],
              ]),
            ),
          if (meetAt != null)
            Marker(
              point: meetAt,
              width: 130,
              height: 86,
              alignment: Alignment.topCenter,
              child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                Pill(context.l10n.meet_meetHere, background: AppColors.nileNavy, foreground: AppColors.sunGold),
                const Icon(Icons.flag_rounded, color: AppColors.nileNavy, size: 40),
              ]),
            ),
        ]),
        SimpleAttributionLayer(builder: (_) => const Text('© OpenStreetMap contributors')),
      ],
    );
  }

  Widget _panel(TripLive live, List<TripMember> sharing, MeetingPoint? meet, LatLng? meetAt, ScrollController scroll) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final distances = {
      for (final m in sharing)
        if (meetAt != null) m.uid: Geo.meters(latLngFromGeo(m.location!), meetAt),
    };
    final farthest = distances.values.fold<double>(1, (a, b) => b > a ? b : a);
    final nearby = meetAt != null && live.canEdit ? _nearby(live, meetAt) : null;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
        boxShadow: [BoxShadow(color: Color(0x1A0B2A5B), blurRadius: 16, offset: Offset(0, -4))],
      ),
      child: ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.lg),
        children: [
          const Center(child: SheetHandle()),
          const SizedBox(height: AppSpacing.md),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: PosterTitle(meet == null ? l10n.meet_pickPoint : l10n.meet_meetAt(meet.label), size: 34, maxLines: 2),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppButton(
              l10n.meet_fairPoint,
              variant: AppButtonVariant.navy,
              size: AppButtonSize.compact,
              expand: false,
              onPressed: () => _fairPoint(live, sharing),
            ),
          ]),
          if (meet == null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(l10n.meet_noPoint, style: text.bodyMedium?.copyWith(color: AppColors.inkMuted)),
            ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < live.members.length; i++) _memberRow(live, live.members[i], meetAt, distances, farthest),
          if (nearby != null) ...[
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              tone: AppCardTone.soft,
              child: Row(children: [
                PosterThumb(size: 56, image: imageForPlace(nearby.place), art: artForPlace(nearby.place)),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l10n.meet_nearbyTitle(nearby.place.name(context.lang), _distance(nearby.meters)),
                        style: text.titleMedium),
                    Text(l10n.meet_nearbyAdd, style: text.bodyMedium?.copyWith(color: AppColors.inkMuted)),
                  ]),
                ),
                AppButton(
                  l10n.meet_add,
                  size: AppButtonSize.compact,
                  expand: false,
                  onPressed: () => _addToToday(live, nearby.place),
                ),
              ]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _memberRow(TripLive live, TripMember m, LatLng? meetAt, Map<String, double> distances, double farthest) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final isMe = m.uid == live.uid;
    final index = live.trip.memberIds.indexOf(m.uid);
    final profile = _profiles[m.uid];
    final name = isMe ? '${profile?.displayName ?? ''} (${l10n.meet_you})' : (profile?.displayName ?? '…');
    final at = m.sharingLocation && m.location != null ? latLngFromGeo(m.location!) : null;
    final meters = distances[m.uid];
    final String status;
    if (at == null) {
      status = l10n.meet_notSharing;
    } else if (meetAt != null && meters != null) {
      status = l10n.meet_distanceMin(_distance(meters), _eta(m.uid, at, meetAt));
    } else {
      status = '';
    }
    return InkWell(
      onTap: at == null ? null : () => _map.move(at, 16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(children: [
          ProfileAvatar(
            uid: m.uid,
            name: profile?.displayName ?? '?',
            photoUrl: profile?.photoUrl,
            size: 40,
            tone: at == null ? AvatarTone.navy : _tones[(index < 0 ? 0 : index) % 3],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(child: Text(name, style: text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis)),
                const SizedBox(width: AppSpacing.sm),
                Text(status, style: text.bodyMedium?.copyWith(color: AppColors.inkMuted)),
              ]),
              const SizedBox(height: AppSpacing.xs),
              // Closer to the meeting point = fuller bar.
              AppProgressBar(value: meters == null ? 0 : (1 - meters / (farthest * 1.25)).clamp(0.08, 1.0)),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Light, desaturated streets tinted towards the app's sky colour.
const _lightMap = ColorFilter.matrix(<double>[
  0.35 * 0.2126, 0.35 * 0.7152, 0.35 * 0.0722, 0, 0.65 * 232, //
  0.35 * 0.2126, 0.35 * 0.7152, 0.35 * 0.0722, 0, 0.65 * 240, //
  0.35 * 0.2126, 0.35 * 0.7152, 0.35 * 0.0722, 0, 0.65 * 255, //
  0, 0, 0, 1, 0,
]);

/// "Sharing location: on" pill over the map; tap to turn sharing on or off.
class _SharingPill extends StatelessWidget {
  const _SharingPill({required this.on, required this.onTap});
  final bool on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.white,
        shape: const StadiumBorder(),
        elevation: 1,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(on ? Icons.my_location : Icons.location_disabled, size: 16, color: on ? AppColors.lapisBlue : AppColors.inkMuted),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  on ? context.l10n.meet_sharingOn : context.l10n.meet_sharingOff,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ]),
          ),
        ),
      );
}
