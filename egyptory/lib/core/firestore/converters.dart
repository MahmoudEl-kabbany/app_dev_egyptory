import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

/// Small helpers used by every model's `fromMap` / `toMap`.

DateTime? dateFrom(Object? v) {
  if (v == null) return null;
  if (v is Timestamp) return v.toDate();
  if (v is DateTime) return v;
  if (v is String) return DateTime.tryParse(v);
  if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
  return null;
}

Timestamp? tsFrom(DateTime? d) => d == null ? null : Timestamp.fromDate(d);

/// Reads an enum stored as its `.name`; falls back if unknown (so old clients
/// don't crash when a new value is added).
T enumFrom<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

List<String> stringList(Object? v) =>
    v is Iterable ? v.map((e) => e.toString()).toList() : const <String>[];

Map<String, dynamic> mapFrom(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

double toDouble(Object? v, [double fallback = 0]) =>
    v is num ? v.toDouble() : fallback;

int toInt(Object? v, [int fallback = 0]) => v is num ? v.toInt() : fallback;

GeoPoint? geoFrom(Object? v) => v is GeoPoint ? v : null;

LatLng latLngFromGeo(GeoPoint g) => LatLng(g.latitude, g.longitude);
GeoPoint geoFromLatLng(LatLng l) => GeoPoint(l.latitude, l.longitude);

/// Removes null values so `set(..., merge: true)` doesn't erase fields.
Map<String, dynamic> withoutNulls(Map<String, dynamic> m) =>
    Map.fromEntries(m.entries.where((e) => e.value != null));
