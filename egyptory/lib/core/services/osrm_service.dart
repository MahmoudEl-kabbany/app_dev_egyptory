import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../config/app_config.dart';
import 'location_service.dart';

/// OSRM routing REST API: walking durations between stops.
/// Used by the route optimizer (Rana) and meeting point ETA (Ashraf).
///
/// The model NEVER orders stops or estimates distances: this service and
/// plain Dart code do.
class OsrmService {
  OsrmService({http.Client? client, this.baseUrl = AppConfig.osrmBaseUrl}) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  /// NxN matrix of walking durations in MINUTES between [points]
  /// (`/table/v1/foot`). Falls back to straight-line estimates if the server
  /// is unreachable, so the planner still works offline.
  Future<List<List<int>>> walkingMatrix(List<LatLng> points) async {
    if (points.length < 2) return [for (final _ in points) [0]];
    final coords = points.map((p) => '${p.longitude},${p.latitude}').join(';');
    final uri = Uri.parse('$baseUrl/table/v1/foot/$coords?annotations=duration');
    try {
      final res = await _client.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        final durations = body['durations'] as List;
        return [
          for (final row in durations)
            [for (final s in row as List) s == null ? 9999 : ((s as num) / 60).ceil()],
        ];
      }
    } catch (_) {
      // fall through to estimate
    }
    return [
      for (final a in points) [for (final b in points) a == b ? 0 : Geo.walkMinutes(a, b)],
    ];
  }

  /// Walking speed used to turn road distance into minutes (5 km/h). Same
  /// figure as `Geo.walkMinutes`.
  static const int walkMetersPerMinute = 83;

  /// Meters reported for a pair OSRM cannot connect: [walkingMatrix]'s 9999
  /// minutes expressed as a distance, so both read as "unreachable".
  static const int unreachableMeters = 9999 * walkMetersPerMinute;

  /// Whole minutes to walk [meters] at [walkMetersPerMinute]; 0 for 0 m.
  static int walkMinutesFromMeters(int meters) => meters <= 0 ? 0 : (meters / walkMetersPerMinute).ceil();

  /// NxN matrix of ROAD distances in METERS between [points]
  /// (`annotations=distance`). Use this instead of [walkingMatrix] durations:
  /// the public demo server ignores the `foot` profile and returns DRIVING
  /// durations (about 50 km/h in the Luxor check), so walking time is
  /// `walkMinutesFromMeters(distance)`. Falls back to straight-line meters if
  /// the server is unreachable; an unconnected pair is [unreachableMeters].
  Future<List<List<int>>> roadDistanceMatrix(List<LatLng> points) async => (await roadDistances(points)).meters;

  /// Same as [roadDistanceMatrix], but also says whether the numbers came from
  /// the server or from the straight-line fallback, so a caller can avoid
  /// remembering estimates as if they were real roads.
  Future<RoadDistances> roadDistances(List<LatLng> points) async {
    if (points.length < 2) return RoadDistances([for (final _ in points) [0]], fromServer: true);
    final coords = points.map((p) => '${p.longitude},${p.latitude}').join(';');
    final uri = Uri.parse('$baseUrl/table/v1/foot/$coords?annotations=distance');
    try {
      final res = await _client.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        final distances = body['distances'] as List;
        return RoadDistances([
          for (final row in distances)
            [for (final m in row as List) m == null ? unreachableMeters : (m as num).round()],
        ], fromServer: true);
      }
    } catch (_) {
      // fall through to estimate
    }
    return RoadDistances([
      for (final a in points) [for (final b in points) a == b ? 0 : Geo.meters(a, b).round()],
    ], fromServer: false);
  }

  /// Walking minutes from [a] to [b] (`/route/v1/foot`).
  Future<int> walkingMinutes(LatLng a, LatLng b) async {
    final m = await walkingMatrix([a, b]);
    return m[0][1];
  }
}

/// Road distances in meters between points, and where they came from.
class RoadDistances {
  const RoadDistances(this.meters, {required this.fromServer});

  /// NxN, row = from, column = to.
  final List<List<int>> meters;

  /// True when the OSRM server answered; false when these are straight-line
  /// estimates because it could not be reached or understood.
  final bool fromServer;
}
