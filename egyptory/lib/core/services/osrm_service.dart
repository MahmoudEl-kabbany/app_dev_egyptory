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

  /// Walking minutes from [a] to [b] (`/route/v1/foot`).
  Future<int> walkingMinutes(LatLng a, LatLng b) async {
    final m = await walkingMatrix([a, b]);
    return m[0][1];
  }
}
