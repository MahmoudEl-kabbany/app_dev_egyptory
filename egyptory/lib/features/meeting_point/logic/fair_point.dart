import 'package:latlong2/latlong.dart';

import '../../../core/firestore/converters.dart';
import '../../../core/models/models.dart';
import '../../../core/services/location_service.dart';

/// "AI fair point" (Fig. 6), computed in code: the centroid of everyone's
/// shared position, snapped to the nearest real place in the city so the
/// group meets somewhere you can name.
///
/// Trips cover a few km at most, so averaging lat/lng is accurate enough.
LatLng? centroid(List<LatLng> points) {
  if (points.isEmpty) return null;
  var lat = 0.0, lng = 0.0;
  for (final p in points) {
    lat += p.latitude;
    lng += p.longitude;
  }
  return LatLng(lat / points.length, lng / points.length);
}

Place? nearestPlace(LatLng to, Iterable<Place> places) {
  Place? best;
  var bestM = double.infinity;
  for (final p in places) {
    final m = Geo.meters(to, latLngFromGeo(p.location));
    if (m < bestM) {
      bestM = m;
      best = p;
    }
  }
  return best;
}

/// The meeting spot for [positions]: the nearest place to their centroid,
/// or the raw centroid when the city has no places. Null with no positions.
({LatLng point, Place? place})? fairPoint(List<LatLng> positions, Iterable<Place> places) {
  final c = centroid(positions);
  if (c == null) return null;
  final place = nearestPlace(c, places);
  return (point: place == null ? c : latLngFromGeo(place.location), place: place);
}
