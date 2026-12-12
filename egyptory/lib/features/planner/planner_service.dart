import 'package:latlong2/latlong.dart';

import '../../core/firestore/converters.dart';
import '../../core/models/models.dart';
import '../../core/services/location_service.dart';
import '../explore/data/places_repository.dart';
import 'taste_merger.dart';

/// Input to the day planner.
class PlanRequest {
  final Trip trip;
  final int dayIndex;

  /// Each member's taste tags (TripMember.tastes); merged by the planner.
  final List<List<String>> memberTastes;

  /// Optional starting point (e.g. "Rebuild from here").
  final Stop? startAfter;

  /// Place ids the planner must not pick again, e.g. places already used on
  /// other days of the trip or already kept earlier in the day ("Rebuild from
  /// here"). Optional: callers that don't know about it keep working.
  final List<String> avoidPlaceIds;

  /// Where the day starts (Explore today: "from here"). The first stop is
  /// chosen with the walk from here counted, and the first leg is timed from
  /// here. Optional: trip plans leave it null.
  final LatLng? startPoint;

  /// Mood tags (taste slugs such as `street-food`) that REPLACE the trip's
  /// tastes for this plan (Explore today). Empty: the trip's tastes are used.
  final List<String> moodTags;

  /// Minutes the day may last, counted from the start time: later stops are
  /// dropped. Null: no limit besides the usual end of day.
  final int? timeBudgetMin;

  /// The minute of the day (since midnight) the day starts at. Null: 09:00, or
  /// where [startAfter] ends.
  final int? startMinute;

  const PlanRequest({
    required this.trip,
    required this.dayIndex,
    this.memberTastes = const [],
    this.startAfter,
    this.avoidPlaceIds = const [],
    this.startPoint,
    this.moodTags = const [],
    this.timeBudgetMin,
    this.startMinute,
  });
}

/// CONTRACT, provided by Rana Ali (day planner + route ordering).
/// Consumed by Mahmoud Ashraf: create-trip "Generate my plan" and "Rebuild
/// from here" call [generatePlan] and save the result with
/// `TripRepository.replaceStops`.
///
/// Proposal 4A: Gemini merges tastes and PICKS candidate stops; ordinary code
/// ORDERS them (OSRM walking time, opening hours, heat, meals). Featured
/// restaurants are added only if they fit and are always labelled; if
/// `trip.noFeatured` (premium) none are added.
abstract class PlannerService {
  /// Returns the ordered stops for one day (ids empty; the repository assigns them).
  Future<List<Stop>> generatePlan(PlanRequest request);

  /// Merges member tastes and flags conflicts, e.g. "Omar skipped museums".
  ({List<String> merged, List<String> conflicts}) mergeTastes(List<List<String>> memberTastes);
}

/// STUB so Ashraf can build the live plan before the AI planner exists.
/// Picks the city's first places (skipping featured if noFeatured) in
/// nearest-neighbour order with straight-line walking estimates.
/// TODO(rana): replace with GeminiPlannerService + RouteOptimizer (OSRM,
/// hours, heat, meals, featured rule).
class StubPlannerService implements PlannerService {
  StubPlannerService(this._places);

  final PlacesRepository _places;

  @override
  Future<List<Stop>> generatePlan(PlanRequest request) async {
    var candidates = await _places.getPlacesInCity(request.trip.cityId);
    if (request.trip.noFeatured) candidates = candidates.where((p) => !p.featured).toList();
    if (candidates.isEmpty) return const [];

    // Nearest-neighbour ordering from the first candidate (code, not AI).
    final ordered = <Place>[candidates.removeAt(0)];
    while (candidates.isNotEmpty && ordered.length < 4) {
      final last = latLngFromGeo(ordered.last.location);
      candidates.sort((a, b) =>
          Geo.meters(last, latLngFromGeo(a.location)).compareTo(Geo.meters(last, latLngFromGeo(b.location))));
      ordered.add(candidates.removeAt(0));
    }

    var minute = 9 * 60;
    final stops = <Stop>[];
    for (var i = 0; i < ordered.length; i++) {
      final p = ordered[i];
      final walk = i == 0 ? null : Geo.walkMinutes(latLngFromGeo(ordered[i - 1].location), latLngFromGeo(p.location));
      minute += walk ?? 0;
      stops.add(Stop(
        id: '',
        dayIndex: request.dayIndex,
        order: i,
        placeId: p.id,
        placeName: p.nameEn,
        startTime: '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}',
        durationMin: p.avgVisitMin,
        walkMinFromPrev: walk,
        proposedBy: 'ai',
        isFeatured: p.featured,
      ));
      minute += p.avgVisitMin;
    }
    return stops;
  }

  @override
  ({List<String> merged, List<String> conflicts}) mergeTastes(List<List<String>> memberTastes) =>
      mergeMemberTastes(memberTastes);
}
