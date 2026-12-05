import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// EVERY location feature reads from this service, never from geolocator
/// directly (proposal section 5D). It switches between real GPS and a
/// simulated position (teleport presets + walk simulator) so the demo works
/// on two Android emulators away from Egypt.
///
/// Owner: Mahmoud Ashraf (demo location service). Consumers: Snap and Listen,
/// Explore today (Rana); check-ins (Magdy); meeting point (Ashraf).
///
/// ```dart
/// final loc = context.read<LocationService>();
/// final here = await loc.current();               // LatLng?
/// loc.positions.listen((p) => ...);               // live updates
/// context.watch<LocationService>().isSimulated;   // it's a ChangeNotifier
/// ```
class LocationService extends ChangeNotifier {
  LocationService({bool simulated = false, LatLng? start})
      : _simulated = simulated, // ignore: prefer_initializing_formals
        _simPosition = start ?? LocationPresets.karnak.position;

  bool _simulated;
  LatLng _simPosition;
  LatLng? _lastReal;
  Timer? _walkTimer;
  StreamSubscription<Position>? _realSub;
  final _controller = StreamController<LatLng>.broadcast();

  bool get isSimulated => _simulated;
  LatLng get simulatedPosition => _simPosition;

  /// Live position stream (real or simulated, whichever is active).
  Stream<LatLng> get positions {
    if (!_simulated) _ensureRealStream();
    return _controller.stream;
  }

  /// Best current position, or null if permission was denied.
  Future<LatLng?> current() async {
    if (_simulated) return _simPosition;
    if (!await ensurePermission()) return null;
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    return _lastReal = LatLng(p.latitude, p.longitude);
  }

  /// Asks for location permission if needed. Returns true when granted.
  Future<bool> ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    return perm == LocationPermission.always || perm == LocationPermission.whileInUse;
  }

  void setSimulated(bool value) {
    if (_simulated == value) return;
    _simulated = value;
    _walkTimer?.cancel();
    if (_simulated) {
      _realSub?.cancel();
      _realSub = null;
      _controller.add(_simPosition);
    } else {
      _ensureRealStream();
    }
    notifyListeners();
  }

  /// Jump to a position (simulated mode only).
  void teleport(LatLng to) {
    _walkTimer?.cancel();
    _simPosition = to;
    if (_simulated) _controller.add(to);
    notifyListeners();
  }

  /// Walk in a straight line to [to] at [speedMps] (default ~5 km/h), emitting
  /// a position every second. Used to demo live distance/ETA.
  void walkTo(LatLng to, {double speedMps = 1.4}) {
    _walkTimer?.cancel();
    const distance = Distance();
    _walkTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      final remaining = distance.as(LengthUnit.Meter, _simPosition, to);
      if (remaining <= speedMps) {
        _simPosition = to;
        t.cancel();
      } else {
        final f = speedMps / remaining;
        _simPosition = LatLng(
          _simPosition.latitude + (to.latitude - _simPosition.latitude) * f,
          _simPosition.longitude + (to.longitude - _simPosition.longitude) * f,
        );
      }
      if (_simulated) _controller.add(_simPosition);
      notifyListeners();
    });
  }

  LatLng? get lastKnown => _simulated ? _simPosition : _lastReal;

  void _ensureRealStream() {
    if (_realSub != null) return;
    _realSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 10),
    ).listen((p) {
      _lastReal = LatLng(p.latitude, p.longitude);
      if (!_simulated) _controller.add(_lastReal!);
    }, onError: (Object e) => debugPrint('LocationService: $e'));
  }

  @override
  void dispose() {
    _walkTimer?.cancel();
    _realSub?.cancel();
    _controller.close();
    super.dispose();
  }
}

/// Distance helpers (code handles geography, never the model).
abstract final class Geo {
  static const _d = Distance();
  static double meters(LatLng a, LatLng b) => _d.as(LengthUnit.Meter, a, b);

  /// Rough walking minutes at 5 km/h. Use OsrmService for real routes.
  static int walkMinutes(LatLng a, LatLng b) => math.max(1, (meters(a, b) / 83).round());
}

/// Named demo positions for the teleport menu.
class LocationPreset {
  final String label;
  final LatLng position;
  const LocationPreset(this.label, this.position);
}

abstract final class LocationPresets {
  static const karnak = LocationPreset('Karnak Temple entrance', LatLng(25.7188, 32.6573));
  static const luxorTemple = LocationPreset('Luxor Temple', LatLng(25.6995, 32.6390));
  static const luxorCorniche = LocationPreset('Luxor Corniche', LatLng(25.7000, 32.6380));
  static const tahrir = LocationPreset('Tahrir Square, Cairo', LatLng(30.0444, 31.2357));
  static const khanElKhalili = LocationPreset('Khan el-Khalili', LatLng(30.0477, 31.2623));
  // Cairo, for demo 2 (joining a public plan): match seeded Cairo places.
  static const egyptianMuseum = LocationPreset('Egyptian Museum, Cairo', LatLng(30.0478, 31.2336));
  static const alMuizz = LocationPreset('Al-Muizz Street', LatLng(30.0510, 31.2617));
  static const alAzhar = LocationPreset('Al-Azhar Mosque', LatLng(30.0457, 31.2627));
  static const citadel = LocationPreset('Citadel of Saladin', LatLng(30.0287, 31.2599));
  static const gizaPyramids = LocationPreset('Giza Pyramids', LatLng(29.9792, 31.1342));
  static const alexandriaLibrary = LocationPreset('Bibliotheca Alexandrina', LatLng(31.2089, 29.9092));

  static const luxor = [karnak, luxorTemple, luxorCorniche];
  static const cairo = [tahrir, egyptianMuseum, khanElKhalili, alMuizz, alAzhar, citadel, gizaPyramids];
  static const all = [...luxor, ...cairo, alexandriaLibrary];

  /// The preset within [withinMeters] of [p], for labels like "Simulated · Karnak".
  static LocationPreset? near(LatLng p, {double withinMeters = 250}) {
    LocationPreset? best;
    var bestM = withinMeters;
    for (final preset in all) {
      final m = Geo.meters(p, preset.position);
      if (m <= bestM) {
        bestM = m;
        best = preset;
      }
    }
    return best;
  }
}
