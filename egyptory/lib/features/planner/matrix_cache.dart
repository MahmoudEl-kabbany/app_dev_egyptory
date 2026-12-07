import 'package:latlong2/latlong.dart';

import '../../core/services/osrm_service.dart' show RoadDistances;
import 'route_optimizer.dart' show DistanceMatrix;

/// A distance source that says whether its answer is real: see
/// `OsrmService.roadDistances`.
typedef CheckedDistanceMatrix = Future<RoadDistances> Function(List<LatLng> points);

/// Remembers road distances between points so planning the same city again does
/// not call the (rate limited) public OSRM server again.
///
/// The cache is keyed by coordinates, not by call: the same set of places in any
/// order, or any subset of an earlier set, is answered from memory. Only a
/// request with at least one unseen pair goes to the source; all its pairs are
/// then remembered. If the source throws, nothing is cached and the error is
/// passed on.
///
/// With [CachingMatrix.checked] only answers the source says are REAL are
/// remembered: when OSRM is down and the straight-line fallback answers, the
/// estimates are used for that plan but the next call asks the server again.
/// A plain [DistanceMatrix] cannot say, so its answers are all treated as real.
class CachingMatrix {
  CachingMatrix(DistanceMatrix source) : _inner = ((points) async => RoadDistances(await source(points), fromServer: true));

  CachingMatrix.checked(CheckedDistanceMatrix source) : _inner = source;

  final CheckedDistanceMatrix _inner;
  final Map<String, int> _meters = {};

  /// How many requests were answered without calling the source.
  int hits = 0;

  /// How many requests went to the source.
  int misses = 0;

  Future<List<List<int>>> call(List<LatLng> points) async {
    final keys = [for (final p in points) _key(p)];
    final cached = _fromCache(keys);
    if (cached != null) {
      hits++;
      return cached;
    }
    misses++;
    final answer = await _inner(points);
    final fresh = answer.meters;
    final valid = fresh.length == points.length && fresh.every((row) => row.length == points.length);
    if (valid && answer.fromServer) {
      for (var i = 0; i < keys.length; i++) {
        for (var j = 0; j < keys.length; j++) {
          _meters['${keys[i]}>${keys[j]}'] = fresh[i][j];
        }
      }
    }
    return fresh;
  }

  void clear() {
    _meters.clear();
    hits = 0;
    misses = 0;
  }

  List<List<int>>? _fromCache(List<String> keys) {
    if (keys.length < 2) return null; // nothing worth caching
    final out = <List<int>>[];
    for (final a in keys) {
      final row = <int>[];
      for (final b in keys) {
        final m = a == b ? 0 : _meters['$a>$b'];
        if (m == null) return null;
        row.add(m);
      }
      out.add(row);
    }
    return out;
  }

  /// Six decimals is about 10 cm: the same place always gets the same key.
  static String _key(LatLng p) => '${p.latitude.toStringAsFixed(6)},${p.longitude.toStringAsFixed(6)}';
}
