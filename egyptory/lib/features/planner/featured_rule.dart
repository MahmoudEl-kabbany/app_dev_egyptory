import 'package:latlong2/latlong.dart';

import '../../core/firestore/converters.dart';
import '../../core/models/models.dart';
import '../../core/services/location_service.dart';
import 'candidates.dart';
import 'route_optimizer.dart';

/// A featured restaurant is only worth adding when it matches at least one of
/// the group's tastes (the guide: "when they fit route, hours and tastes").
/// A group that picked no tastes accepts any.
const bool featuredNeedsTasteMatch = true;

const String featuredNote = 'Featured';

class FeaturedOutcome {
  const FeaturedOutcome(this.route, [this.inserted]);

  /// The route to use: the original one, or the one with the restaurant in it.
  final OptimizedRoute route;

  /// The featured restaurant that was added, or null.
  final Place? inserted;

  bool get wasInserted => inserted != null;
}

/// Adds ONE featured restaurant to a day's route, when it fits. Plain code.
///
/// Never when [noFeatured] (premium trip) or [isPremium]. Otherwise the best
/// featured restaurant is the one that matches the group's tastes most, then
/// the one nearest the middle of the route, then by id. It is tried by running
/// the [optimizer] again with the restaurant added as the lowest-priority
/// place, and kept only if:
///  * it is in the new route, in a meal slot the restaurant is featured for,
///  * no other place was dropped, and nothing finishes after 21:30,
///  * the route has at most the pace's stop cap + 1 stops.
/// Otherwise the original [route] is returned untouched.
///
/// [picked] is the list that produced [route] (the optimizer's input), and
/// [startMinute] / [startPoint] the values it was run with.
/// [featuredSlots] maps a restaurant's place id to the meals it is featured
/// for; a missing or empty entry means lunch and dinner.
Future<FeaturedOutcome> applyFeaturedRule({
  required RouteOptimizer optimizer,
  required OptimizedRoute route,
  required List<Place> picked,
  required List<Place> featuredRestaurants,
  required List<String> mergedTastes,
  required bool noFeatured,
  required bool isPremium,
  required DateTime day,
  required Pace pace,
  int startMinute = defaultStartMinute,
  LatLng? startPoint,
  Map<String, List<MealSlot>> featuredSlots = const {},
}) async {
  if (noFeatured || isPremium || route.stops.isEmpty) return FeaturedOutcome(route);
  try {
    final best = _best(route, featuredRestaurants, mergedTastes);
    if (best == null) return FeaturedOutcome(route);

    final allowed = _allowedSlots(featuredSlots[best.id]);
    if (allowed.isEmpty) return FeaturedOutcome(route);

    final cap = paceStopCap[pace] ?? paceStopCap[Pace.medium]!;
    final trial = await optimizer.optimize(
      places: [...picked, best],
      day: day,
      startMinute: startMinute,
      pace: pace,
      startPoint: startPoint,
      maxStops: cap + 1,
    );

    final stop = trial.stops.where((s) => s.place.id == best.id).firstOrNull;
    if (stop == null) return FeaturedOutcome(route);
    final newlyDropped = trial.droppedPlaceIds.toSet().difference(route.droppedPlaceIds.toSet());
    if (newlyDropped.isNotEmpty) return FeaturedOutcome(route);
    if (trial.stops.length > cap + 1) return FeaturedOutcome(route);
    if (trial.stops.any((s) => s.leaveMin > dayEndMinute)) return FeaturedOutcome(route);
    final slot = stop.startMin <= mealSplitMinute ? MealSlot.lunch : MealSlot.dinner;
    if (!allowed.contains(slot)) return FeaturedOutcome(route);

    return FeaturedOutcome(
      OptimizedRoute(
        stops: [for (final s in trial.stops) s.place.id == best.id ? _labelled(s) : s],
        droppedPlaceIds: trial.droppedPlaceIds,
        notes: trial.notes,
      ),
      best,
    );
  } catch (_) {
    return FeaturedOutcome(route);
  }
}

/// Lunch and dinner are the slots the optimizer can place a restaurant in.
Set<MealSlot> _allowedSlots(List<MealSlot>? slots) {
  const both = {MealSlot.lunch, MealSlot.dinner};
  if (slots == null || slots.isEmpty) return both;
  return slots.toSet().intersection(both);
}

Place? _best(OptimizedRoute route, List<Place> restaurants, List<String> mergedTastes) {
  final onRoute = {for (final s in route.stops) s.place.id};
  final pool = [
    for (final p in restaurants)
      if (p.type == PlaceType.restaurant && p.featured && !onRoute.contains(p.id)) p,
  ];
  final scored = [
    for (final p in pool) (place: p, taste: matchingTags(p, mergedTastes)),
  ];
  final eligible = featuredNeedsTasteMatch && mergedTastes.isNotEmpty ? scored.where((e) => e.taste > 0).toList() : scored;
  if (eligible.isEmpty) return null;

  final mid = _midpoint(route);
  eligible.sort((a, b) {
    final byTaste = b.taste.compareTo(a.taste);
    if (byTaste != 0) return byTaste;
    final byDistance = Geo.meters(mid, latLngFromGeo(a.place.location)).compareTo(Geo.meters(mid, latLngFromGeo(b.place.location)));
    if (byDistance != 0) return byDistance;
    return a.place.id.compareTo(b.place.id);
  });
  return eligible.first.place;
}

/// The average position of the route's stops.
LatLng _midpoint(OptimizedRoute route) {
  var lat = 0.0, lng = 0.0;
  for (final s in route.stops) {
    final p = latLngFromGeo(s.place.location);
    lat += p.latitude;
    lng += p.longitude;
  }
  return LatLng(lat / route.stops.length, lng / route.stops.length);
}

ScheduledStop _labelled(ScheduledStop s) => ScheduledStop(
      place: s.place,
      arriveMin: s.arriveMin,
      startMin: s.startMin,
      leaveMin: s.leaveMin,
      travelMinFromPrev: s.travelMinFromPrev,
      taxi: s.taxi,
      note: s.note == null ? featuredNote : '$featuredNote · ${s.note}',
    );
