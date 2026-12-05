import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../core/firestore/converters.dart';
import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/osrm_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../trips/data/trip_repository.dart';
import '../../trips/widgets/trip_live_builder.dart';
import '../data/member_location_publisher.dart';
import '../logic/fair_point.dart';
import '../widgets/location_sim_sheet.dart';

/// Meeting point (Fig. 6). Members opt in to share their position (real GPS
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
  final _names = <String, String>{};
  final _etas = <String, _Eta>{};
  final _etaInFlight = <String>{};
  bool _toggling = false;
  bool _resumeChecked = false;

  void _loadNames(List<String> uids) {
    final db = context.read<Db>();
    for (final u in uids.where((u) => !_names.containsKey(u))) {
      _names[u] = '…';
      db.publicProfile(u).get().then((s) {
        if (mounted) setState(() => _names[u] = s.data()?.displayName ?? '?');
      });
    }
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
      messenger.showSnackBar(SnackBar(content: Text('$e')));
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
      messenger.showSnackBar(SnackBar(content: Text('$e')));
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TripLiveBuilder(
      tripId: widget.tripId,
      builder: (context, live) {
        _loadNames(live.trip.memberIds);
        _resumeIfNeeded(live);
        final sharing = live.members.where((m) => m.sharingLocation && m.location != null).toList();
        final meet = live.trip.meetingPoint;
        final meetAt = meet == null ? null : latLngFromGeo(meet.location);
        final center = meetAt ??
            (sharing.isNotEmpty ? latLngFromGeo(sharing.first.location!) : null) ??
            (live.city != null ? latLngFromGeo(live.city!.center) : LocationPresets.karnak.position);
        final iShare = live.me?.sharingLocation ?? false;

        return Scaffold(
          appBar: AppBar(title: Text(l10n.trips_menuMeet), actions: [LocationChip(walkTarget: meetAt)]),
          body: Column(children: [
            Expanded(
              flex: 3,
              child: FlutterMap(
                mapController: _map,
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: 15,
                  onLongPress: (_, at) => _setPoint(live, at),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.egyptory.app',
                  ),
                  MarkerLayer(markers: [
                    if (meetAt != null)
                      Marker(
                        point: meetAt,
                        width: 44,
                        height: 44,
                        alignment: Alignment.topCenter,
                        child: const Icon(Icons.flag_circle, color: AppColors.nileNavy, size: 44),
                      ),
                    for (final m in sharing)
                      Marker(
                        point: latLngFromGeo(m.location!),
                        width: 40,
                        height: 40,
                        child: _MemberDot(
                          name: _names[m.uid] ?? '?',
                          isMe: m.uid == live.uid,
                        ),
                      ),
                  ]),
                  SimpleAttributionLayer(builder: (_) => const Text('© OpenStreetMap contributors')),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                children: [
                  SwitchListTile(
                    title: Text(l10n.meet_share),
                    subtitle: Text(l10n.meet_shareHint),
                    value: iShare,
                    onChanged: _toggling ? null : (v) => _toggleSharing(live, v),
                  ),
                  ListTile(
                    leading: const Icon(Icons.flag_circle, color: AppColors.nileNavy),
                    title: Text(meet?.label ?? l10n.meet_point),
                    subtitle: meet == null ? Text(l10n.meet_noPoint) : null,
                    onTap: meetAt == null ? null : () => _map.move(meetAt, 16),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: FilledButton.tonalIcon(
                      onPressed: () => _fairPoint(live, sharing),
                      icon: const Icon(Icons.auto_awesome, size: 18),
                      label: Text(l10n.meet_fairPoint),
                    ),
                  ),
                  const Divider(),
                  for (final m in live.members) _memberRow(live, m, meetAt),
                ],
              ),
            ),
          ]),
        );
      },
    );
  }

  Widget _memberRow(TripLive live, TripMember m, LatLng? meetAt) {
    final l10n = context.l10n;
    final isMe = m.uid == live.uid;
    final name = isMe ? '${_names[m.uid] ?? ''} (${l10n.meet_you})' : (_names[m.uid] ?? '…');
    final at = m.sharingLocation && m.location != null ? latLngFromGeo(m.location!) : null;
    String? subtitle;
    if (at == null) {
      subtitle = l10n.meet_notSharing;
    } else if (meetAt != null) {
      final km = (Geo.meters(at, meetAt) / 1000).toStringAsFixed(1);
      subtitle = l10n.meet_away(km, _eta(m.uid, at, meetAt));
    }
    return ListTile(
      dense: true,
      leading: _MemberDot(name: _names[m.uid] ?? '?', isMe: isMe, dimmed: at == null),
      title: Text(name),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: m.simulated && at != null ? Pill(l10n.meet_simulated, background: AppColors.goldTint) : null,
      onTap: at == null ? null : () => _map.move(at, 16),
    );
  }
}

class _MemberDot extends StatelessWidget {
  const _MemberDot({required this.name, this.isMe = false, this.dimmed = false});
  final String name;
  final bool isMe;
  final bool dimmed;

  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: 18,
        backgroundColor: dimmed ? Colors.grey.shade400 : (isMe ? AppColors.sunGold : AppColors.lapisBlue),
        child: CircleAvatar(
          radius: 15,
          backgroundColor: dimmed ? Colors.grey : AppColors.nileNavy,
          child: Text(
            name.isEmpty || name == '…' ? '?' : name.characters.first.toUpperCase(),
            style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w700),
          ),
        ),
      );
}
