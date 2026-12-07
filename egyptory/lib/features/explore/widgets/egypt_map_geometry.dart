import 'dart:math' as math;
import 'dart:ui';

import '../../../core/models/models.dart';
import '../data/city_status.dart';
import '../data/egypt_paths.dart';
import '../data/map_destinations.dart';

/// OWNER: Rana Ali. Pure geometry for the Egypt map: no widgets, so it can be
/// unit-tested (hit-testing, marker placement, zoom targets).
///
/// All coordinates are on the 366 x 352 artboard of Main.dc.html.
abstract final class EgyptMapGeometry {
  /// Latitude/longitude to artboard position (equirectangular, see MAP_SPEC.md).
  static Offset project(double lat, double lng) =>
      Offset(lng * egyptLonScale + egyptLonOffset, lat * egyptLatScale + egyptLatOffset);

  static final Map<String, Path> _paths = {
    for (final g in egyptGovernorates)
      g.cityId: () {
        final p = Path()..fillType = PathFillType.evenOdd;
        for (final r in g.rings) {
          p.moveTo(r[0], r[1]);
          for (var i = 2; i < r.length; i += 2) {
            p.lineTo(r[i], r[i + 1]);
          }
          p.close();
        }
        return p;
      }(),
  };

  /// One filled path per governorate, keyed by cityId.
  static Map<String, Path> get paths => _paths;

  static final Map<String, Rect> _bounds = {for (final e in _paths.entries) e.key: e.value.getBounds()};

  static Rect boundsOf(String cityId) => _bounds[cityId] ?? Rect.zero;

  /// The governorate under [artboardPoint], or null over the sea.
  static String? governorateAt(Offset artboardPoint) {
    for (final e in _paths.entries) {
      if (_bounds[e.key]!.contains(artboardPoint) && e.value.contains(artboardPoint)) return e.key;
    }
    return null;
  }

  /// The tappable pin nearest to [artboardPoint] within [radius] artboard px.
  static MapMarker? markerAt(Offset artboardPoint, List<MapMarker> markers, double radius) {
    MapMarker? best;
    var bestDist = radius;
    for (final m in markers) {
      final d = (m.position - artboardPoint).distance;
      if (d <= bestDist) {
        best = m;
        bestDist = d;
      }
    }
    return best;
  }

  /// What a tap at [artboardPoint] means: a marker wins over the governorate
  /// below it, so small pins stay easy to hit.
  static String? cityIdAt(Offset artboardPoint, List<MapMarker> markers, {double markerRadius = 14}) =>
      markerAt(artboardPoint, markers, markerRadius)?.cityId ?? governorateAt(artboardPoint);

  /// Every pin to draw: a bold marker for each explored or available city
  /// (at the city centre unless [mapCityStyles] nudges it), and a muted dot for
  /// each curated destination whose governorate is still coming soon.
  static List<MapMarker> markers({
    required Iterable<City> cities,
    required Map<String, CityStatus> statuses,
    String lang = 'en',
  }) {
    final out = <MapMarker>[];
    for (final d in mapDestinations) {
      if ((statuses[d.cityId] ?? CityStatus.comingSoon) != CityStatus.comingSoon) continue;
      out.add(MapMarker(
        cityId: d.cityId,
        position: project(d.lat, d.lng),
        label: d.name,
        spot: d.label,
        status: CityStatus.comingSoon,
      ));
    }
    for (final c in cities) {
      final status = statuses[c.id] ?? CityStatus.comingSoon;
      if (status == CityStatus.comingSoon) continue;
      final style = mapCityStyles[c.id] ?? const MapCityStyle();
      out.add(MapMarker(
        cityId: c.id,
        position: project(style.lat ?? c.center.latitude, style.lng ?? c.center.longitude),
        label: style.nameOverride ?? c.name(lang),
        spot: style.label,
        status: status,
      ));
    }
    return out;
  }

  /// Scale and translation that frame [cityId] in a [view]-sized viewport,
  /// where one artboard px is [artToView] view px.
  static (double scale, Offset translation) zoomTarget(
    String cityId,
    Size view,
    double artToView, {
    double minScale = 2,
    double maxScale = 6,
    double fill = 0.6,
  }) {
    final r = boundsOf(cityId);
    if (r.isEmpty) return (1, Offset.zero);
    final w = r.width * artToView, h = r.height * artToView;
    final scale = math.min(view.width / w, view.height / h) * fill;
    final s = scale.clamp(minScale, maxScale).toDouble();
    final c = r.center * artToView;
    // Keep the scaled map covering the viewport (no empty strip at the edges).
    final tx = (view.width / 2 - c.dx * s).clamp(view.width - view.width * s, 0.0).toDouble();
    final ty = (view.height / 2 - c.dy * s).clamp(view.height - view.height * s, 0.0).toDouble();
    return (s, Offset(tx, ty));
  }
}

/// A pin on the map: an explored / available city, or a muted destination.
class MapMarker {
  const MapMarker({
    required this.cityId,
    required this.position,
    required this.label,
    required this.spot,
    required this.status,
  });

  /// Governorate this pin opens (hub, or the "Coming soon" sheet).
  final String cityId;
  final Offset position;
  final String label;
  final MapLabelSpot spot;
  final CityStatus status;
}
