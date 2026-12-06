import 'package:latlong2/latlong.dart';

import 'route_optimizer.dart' show DistanceMatrix;

/// Remembers road distances between points so planning the same city again does
/// not call the (rate limited) public OSRM server again.
///
/// The cache is keyed by coordinates, not by call: the same set of places in any
/// order, or any subset of an earlier set, is answered from memory. Only a
/// request with at least one unseen pair goes to [inner]; all its pairs are then
/// remembered. If [inner] throws, nothing is cached and the error is passed on.
///
/// Caveat: `OsrmService.roadDistanceMatrix` answers with straight-line meters
/// when the server is down, and those are cached like real ones until [clear].
class CachingMatrix {
  CachingMatrix(this.inner);

  final DistanceMatrix inner;
  final Map<String, int> _meters = {};

  /// How many requests were answered without calling [inner].
  int hits = 0;

  /// How many requests went to [inner].
  int misses = 0;

  Future<List<List<int>>> call(List<LatLng> points) async {
    final keys = [for (final p in points) _key(p)];
    final cached = _fromCache(keys);
    if (cached != null) {
      hits++;
      return cached;
    }
    misses++;
    final fresh = await inner(points);
    final valid = fresh.length == points.length && fresh.every((row) => row.length == points.length);
    if (valid) {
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
