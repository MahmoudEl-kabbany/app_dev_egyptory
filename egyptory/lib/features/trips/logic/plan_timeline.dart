import '../../../core/firestore/converters.dart';
import '../../../core/models/models.dart';
import '../../../core/services/location_service.dart';

/// Recomputes the timeline of one day after a manual edit (reorder, add,
/// remove). Code, not AI: order is the list order, walking minutes come from
/// straight-line estimates between places, and each stop starts when the
/// previous one ends plus the walk.
///
/// [placesById] supplies coordinates; a stop whose place is unknown gets no
/// walking time.
///
/// Only for MANUAL edits. Planner output already has real times (opening
/// hours, meals, OSRM and taxi hops): never retime it, use [reorderOnly].
/// Trade-off: after a manual edit, a planner taxi hop becomes a straight-line
/// walking estimate.
List<Stop> retime(
  List<Stop> ordered,
  Map<String, Place> placesById, {
  required int dayIndex,
  int? startMinute,
}) {
  var minute = startMinute ?? parseHm(ordered.firstOrNull?.startTime) ?? 9 * 60;
  final out = <Stop>[];
  for (var i = 0; i < ordered.length; i++) {
    final s = ordered[i];
    int? walk;
    if (i > 0) {
      final a = placesById[ordered[i - 1].placeId];
      final b = placesById[s.placeId];
      if (a != null && b != null) {
        walk = Geo.walkMinutes(latLngFromGeo(a.location), latLngFromGeo(b.location));
      }
      minute += walk ?? 0;
    }
    out.add(Stop(
      id: s.id,
      dayIndex: dayIndex,
      order: i,
      placeId: s.placeId,
      placeName: s.placeName,
      startTime: formatHm(minute),
      durationMin: s.durationMin,
      walkMinFromPrev: walk,
      proposedBy: s.proposedBy,
      isFeatured: s.isFeatured,
      boostCount: s.boostCount,
      vetoCount: s.vetoCount,
      note: s.note,
      reason: s.reason,
    ));
    minute += s.durationMin;
  }
  return out;
}

/// Renumbers [stops] 0..n-1 for [dayIndex] and changes nothing else, so the
/// planner's start times, durations and travel minutes are kept.
List<Stop> reorderOnly(List<Stop> stops, {required int dayIndex}) =>
    [for (var i = 0; i < stops.length; i++) stops[i].copyWith(order: i, dayIndex: dayIndex)];

/// "09:30" → 570. Returns null for null/invalid input.
int? parseHm(String? hm) {
  if (hm == null) return null;
  final parts = hm.split(':');
  if (parts.length != 2) return null;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null) return null;
  return h * 60 + m;
}

/// 570 → "09:30" (wraps past midnight).
String formatHm(int minute) {
  final m = minute % (24 * 60);
  return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
}

/// A new stop for [place], to be inserted and then [retime]d.
Stop stopForPlace(Place place, {required String proposedBy, required int dayIndex}) => Stop(
      id: '',
      dayIndex: dayIndex,
      order: 0,
      placeId: place.id,
      placeName: place.nameEn,
      durationMin: place.avgVisitMin,
      proposedBy: proposedBy,
      isFeatured: place.featured,
    );
