import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../../core/firestore/converters.dart';
import '../../core/models/models.dart';
import '../../core/services/local_cache.dart';
import '../../core/services/location_service.dart';
import '../explore/data/places_repository.dart';

/// Sub-elements of places within this many metres are the Snap candidates.
const double snapRadiusMeters = 400;

/// OWNER: Rana Ali. A position picked on the Snap location map. When set it
/// wins over [LocationService]; clearing it brings the real position back.
class SimulatedLocation extends ChangeNotifier {
  LatLng? _position;

  LatLng? get position => _position;
  bool get isSet => _position != null;

  void set(LatLng position) {
    _position = position;
    notifyListeners();
  }

  void clear() {
    if (_position == null) return;
    _position = null;
    notifyListeners();
  }
}

/// LocalCache key (settings box) of the last position Snap used, so the
/// location map can open on it at once.
const String snapLastSpotKey = 'snap_lastSpot';

/// The last position Snap used, or null.
LatLng? readLastSnapSpot(LocalCache cache) {
  final m = cache.getMap(LocalCache.settingsBox, snapLastSpotKey);
  final lat = m?['lat'], lng = m?['lng'];
  return lat is num && lng is num ? LatLng(lat.toDouble(), lng.toDouble()) : null;
}

Future<void> saveLastSnapSpot(LocalCache cache, LatLng p) =>
    cache.put(LocalCache.settingsBox, snapLastSpotKey, {'lat': p.latitude, 'lng': p.longitude});

/// Where the visitor is, and whether that position is simulated.
typedef SnapPosition = ({LatLng? position, bool simulated});

/// The simulated position if one is set, otherwise [LocationService.current]
/// (null when there is no permission or no fix in time).
Future<SnapPosition> currentSnapPosition(SimulatedLocation sim, LocationService location) async {
  final simulated = sim.position;
  if (simulated != null) return (position: simulated, simulated: true);
  try {
    final p = await location.current().timeout(const Duration(seconds: 10));
    return (position: p, simulated: p != null && location.isSimulated);
  } catch (e) {
    debugPrint('Snap position: $e');
    return (position: null, simulated: false);
  }
}

enum SnapContextStatus {
  /// No position and no place: open the location map.
  needsLocation,

  /// The place is known but there is nothing to identify there.
  empty,

  /// Candidates are ready.
  ready,
}

/// What Snap is looking at: the place for the pill and the candidate
/// sub-elements the photo is matched against.
class SnapContext {
  const SnapContext({required this.status, this.place, this.distanceMeters, this.simulated = false, this.candidates = const []});

  final SnapContextStatus status;

  /// The given place, or the nearest one to the position.
  final Place? place;

  /// From the position to [place], when there is a position.
  final double? distanceMeters;
  final bool simulated;
  final List<SubElement> candidates;
}

/// Builds the [SnapContext]. With [placeId], that place and its
/// sub-elements. Otherwise from [position]: the nearest place for the pill,
/// and the sub-elements of every place within [snapRadiusMeters].
Future<SnapContext> resolveSnapContext({required PlacesRepository places, String? placeId, LatLng? position, bool simulated = false}) async {
  if (placeId != null) {
    final place = await places.getPlace(placeId);
    final subs = place == null ? const <SubElement>[] : await places.getSubElements(placeId);
    return SnapContext(
      status: subs.isEmpty ? SnapContextStatus.empty : SnapContextStatus.ready,
      place: place,
      distanceMeters: place == null || position == null ? null : Geo.meters(position, latLngFromGeo(place.location)),
      simulated: simulated,
      candidates: subs,
    );
  }
  if (position == null) return const SnapContext(status: SnapContextStatus.needsLocation);
  final sorted = await places.placesByDistance(position);
  if (sorted.isEmpty) return SnapContext(status: SnapContextStatus.empty, simulated: simulated);
  final near = [
    for (final (p, d) in sorted)
      if (d <= snapRadiusMeters) p,
  ];
  final subs = [for (final list in await Future.wait(near.map((p) => places.getSubElements(p.id)))) ...list];
  return SnapContext(
    status: subs.isEmpty ? SnapContextStatus.empty : SnapContextStatus.ready,
    place: sorted.first.$1,
    distanceMeters: sorted.first.$2,
    simulated: simulated,
    candidates: subs,
  );
}
