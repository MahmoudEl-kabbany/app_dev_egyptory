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
  const FeaturedOutcome(this.route, [this.inserted, this.replaced]);

  /// The route to use: the original one, or the one with the restaurant in it.
  final OptimizedRoute route;

  /// The featured restaurant that was added, or null.
  final Place? inserted;

  /// The regular restaurant the featured one took the place of, or null.
  final Place? replaced;

  bool get wasInserted => inserted != null;
  bool get wasSwap => replaced != null;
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
///
/// If that does not work because a regular (not featured) restaurant already
/// holds the meal the featured one would take, the featured restaurant may
/// REPLACE it: the lowest-priority regular restaurant in that meal is removed
/// and the day is optimized again, under the same rules. A route with no
/// regular restaurant in that meal is never touched this way.
///
/// If nothing is accepted the original [route] is returned untouched.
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
  Set<String>? familyTripEligiblePlaceIds,
}) async {
  if (noFeatured || isPremium || route.stops.isEmpty) {
    return FeaturedOutcome(route);
  }
  try {
    final best = _best(
      route,
      featuredRestaurants,
      mergedTastes,
      familyTripEligiblePlaceIds: familyTripEligiblePlaceIds,
    );
    if (best == null) return FeaturedOutcome(route);

    final allowed = _allowedSlots(featuredSlots[best.id]);
    if (allowed.isEmpty) return FeaturedOutcome(route);

    final cap = paceStopCap[pace] ?? paceStopCap[Pace.medium]!;
    Future<OptimizedRoute> run(List<Place> places) => optimizer.optimize(
      places: places,
      day: day,
      startMinute: startMinute,
      pace: pace,
      startPoint: startPoint,
      maxStops: cap + 1,
    );

    /// The trial's stop for [best] if the trial obeys every rule, else null.
    ScheduledStop? accepted(OptimizedRoute trial, {MealSlot? mustLandIn}) {
      final stop = trial.stops.where((s) => s.place.id == best.id).firstOrNull;
      if (stop == null) return null;
      if (trial.droppedPlaceIds
          .toSet()
          .difference(route.droppedPlaceIds.toSet())
          .isNotEmpty) {
        return null;
      }
      if (trial.stops.length > cap + 1) return null;
      if (trial.stops.any((s) => s.leaveMin > dayEndMinute)) return null;
      final slot = _slotOf(stop);
      if (!allowed.contains(slot) ||
          (mustLandIn != null && slot != mustLandIn)) {
        return null;
      }
      return stop;
    }

    // 1. Just add it.
    final plain = await run([...picked, best]);
    if (accepted(plain) != null) {
      return FeaturedOutcome(
        OptimizedRoute(
          stops: [
            for (final s in plain.stops)
              s.place.id == best.id ? _labelled(s) : s,
          ],
          droppedPlaceIds: plain.droppedPlaceIds,
          notes: plain.notes,
        ),
        best,
      );
    }

    // 2. Take the place of a regular restaurant in the same meal.
    final priority = {for (var i = 0; i < picked.length; i++) picked[i].id: i};
    for (final slot in const [MealSlot.lunch, MealSlot.dinner]) {
      if (!allowed.contains(slot)) continue;
      final regulars =
          [
            for (final s in route.stops)
              if (s.place.type == PlaceType.restaurant &&
                  !s.place.featured &&
                  _slotOf(s) == slot)
                s.place,
          ]..sort(
            (a, b) => (priority[b.id] ?? -1).compareTo(priority[a.id] ?? -1),
          ); // lowest priority first
      if (regulars.isEmpty) continue;

      final out = regulars.first;
      final trial = await run([...picked.where((p) => p.id != out.id), best]);
      if (accepted(trial, mustLandIn: slot) == null) continue;

      // The replaced restaurant is reported with the other drops, in picker order.
      final entries =
          [
            for (var i = 0; i < trial.droppedPlaceIds.length; i++)
              (id: trial.droppedPlaceIds[i], note: trial.notes[i]),
            (
              id: out.id,
              note:
                  '${out.nameEn} was replaced by the featured ${best.nameEn}.',
            ),
          ]..sort(
            (a, b) => (priority[a.id] ?? 1 << 20).compareTo(
              priority[b.id] ?? 1 << 20,
            ),
          );
      return FeaturedOutcome(
        OptimizedRoute(
          stops: [
            for (final s in trial.stops)
              s.place.id == best.id ? _labelled(s) : s,
          ],
          droppedPlaceIds: [for (final e in entries) e.id],
          notes: [for (final e in entries) e.note],
        ),
        best,
        out,
      );
    }
    return FeaturedOutcome(route);
  } catch (_) {
    return FeaturedOutcome(route);
  }
}

/// Which meal a restaurant stop is: lunch up to 16:30, dinner after.
MealSlot _slotOf(ScheduledStop s) =>
    s.startMin <= mealSplitMinute ? MealSlot.lunch : MealSlot.dinner;

/// Lunch and dinner are the slots the optimizer can place a restaurant in.
Set<MealSlot> _allowedSlots(List<MealSlot>? slots) {
  const both = {MealSlot.lunch, MealSlot.dinner};
  if (slots == null || slots.isEmpty) return both;
  return slots.toSet().intersection(both);
}

Place? _best(
  OptimizedRoute route,
  List<Place> restaurants,
  List<String> mergedTastes, {
  Set<String>? familyTripEligiblePlaceIds,
}) {
  final onRoute = {for (final s in route.stops) s.place.id};
  final pool = [
    for (final p in restaurants)
      if (p.type == PlaceType.restaurant &&
          p.featured &&
          !onRoute.contains(p.id) &&
          (familyTripEligiblePlaceIds == null ||
              familyTripEligiblePlaceIds.contains(p.id)))
        p,
  ];
  final scored = [
    for (final p in pool) (place: p, taste: matchingTags(p, mergedTastes)),
  ];
  final eligible = featuredNeedsTasteMatch && mergedTastes.isNotEmpty
      ? scored.where((e) => e.taste > 0).toList()
      : scored;
  if (eligible.isEmpty) return null;

  final mid = _midpoint(route);
  eligible.sort((a, b) {
    final byTaste = b.taste.compareTo(a.taste);
    if (byTaste != 0) return byTaste;
    final byDistance = Geo.meters(
      mid,
      latLngFromGeo(a.place.location),
    ).compareTo(Geo.meters(mid, latLngFromGeo(b.place.location)));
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
