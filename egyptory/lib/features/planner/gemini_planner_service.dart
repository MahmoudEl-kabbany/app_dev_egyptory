import 'package:flutter/foundation.dart' show debugPrint;
import 'package:latlong2/latlong.dart';

import '../../core/firestore/converters.dart';
import '../../core/models/models.dart';
import '../../core/services/gemini_client.dart';
import '../../core/services/osrm_service.dart';
import '../explore/data/places_repository.dart';
import 'candidates.dart';
import 'featured_rule.dart';
import 'matrix_cache.dart';
import 'planner_service.dart';
import 'route_optimizer.dart';
import 'stop_reasons.dart';
import 'taste_merger.dart';
import 'taste_picker.dart';

/// Everything the debug screen wants to know about one planned day.
class PlanDebug {
  const PlanDebug({
    this.stops = const [],
    this.scheduled = const [],
    this.dropped = const [],
    this.notes = const [],
    this.source = PickSource.code,
    this.featuredInserted = false,
    this.featuredId,
    this.featuredReplacedId,
    this.pickedIds = const [],
    this.fallbackReason,
    this.candidatesSent,
    this.prompt,
    this.reasons = const {},
    this.reasonsFailure,
  });

  /// What [PlannerService.generatePlan] returns: ids empty, the repository assigns them.
  final List<Stop> stops;
  final List<ScheduledStop> scheduled;

  /// Places that were picked but could not be used (or were swapped for the
  /// featured restaurant), in picker order.
  final List<String> dropped;

  /// The reasons for [dropped].
  final List<String> notes;

  /// Who chose the places: Gemini, or the code fallback.
  final PickSource source;
  final bool featuredInserted;
  final String? featuredId;

  /// The regular restaurant the featured one took the place of, if any.
  final String? featuredReplacedId;

  /// What the picker chose, most important first (before ordering and dropping).
  final List<String> pickedIds;

  /// Why the code picker answered instead of Gemini (null when Gemini did).
  final String? fallbackReason;

  /// How many candidates the picker was offered.
  final int? candidatesSent;

  /// The prompt sent to Gemini (null when none was).
  final String? prompt;

  /// Minutes on the road (walking and taxi) between the stops.
  int get totalTravelMin =>
      scheduled.fold(0, (sum, s) => sum + s.travelMinFromPrev);

  /// Minutes of outdoor visits that fall inside the hot hours (11:00-16:00).
  int get totalHotMin => scheduled.fold(0, (sum, s) {
    if (!s.place.outdoor) return sum;
    final from = s.startMin > heatStartMinute ? s.startMin : heatStartMinute;
    final to = s.leaveMin < heatEndMinute ? s.leaveMin : heatEndMinute;
    return sum + (to > from ? to - from : 0);
  });

  /// The AI reason for each stop (placeId -> one sentence). Also stored in each
  /// `Stop.reason` (`Stop.note` keeps only the taxi, heat, featured and wait notes).
  /// Empty when there are none.
  final Map<String, String> reasons;

  /// Why [reasons] is empty: a failure, or why the call was skipped. Null when
  /// there are reasons (or nothing was planned).
  final String? reasonsFailure;

  /// How many times the day moves between areas (e.g. across the Nile).
  int get areaSwitches => countAreaSwitches(scheduled);

  /// Minutes spent waiting (for doors to open, or for a meal slot).
  int get totalWaitMin => scheduled.fold(0, (sum, s) => sum + s.waitMin);
}

/// The AI day planner (proposal 4A). Gemini picks WHICH places suit the group;
/// plain code orders them (OSRM distances, opening hours, heat, meals, taxis)
/// and decides whether a featured restaurant fits.
///
/// generatePlan NEVER throws. If the model fails, the code picker takes over; if
/// something else fails, the answer is an empty list.
class GeminiPlannerService implements PlannerService {
  GeminiPlannerService({
    required this.places,
    TastePicker? picker,
    DistanceMatrix? matrix,
    CheckedDistanceMatrix? checkedMatrix,
    this.isPremium,
    Future<List<Restaurant>> Function(String cityId)? restaurants,
    this.reasoner,
  }) : _picker = picker ?? CodeTastePicker(),
       _matrix = checkedMatrix != null
           ? CachingMatrix.checked(checkedMatrix)
           : matrix != null
           ? CachingMatrix(matrix)
           : CachingMatrix.checked(OsrmService().roadDistances),
       _restaurants = restaurants ?? places.getRestaurantsInCity;

  /// The app's wiring: Gemini through the shared [GeminiClient] (falling back to
  /// the code picker) and OSRM through the shared [OsrmService].
  factory GeminiPlannerService.fromServices({
    required PlacesRepository places,
    required GeminiClient gemini,
    required OsrmService osrm,
    bool Function()? isPremium,
  }) => GeminiPlannerService(
    places: places,
    picker: FallbackTastePicker(
      GeminiTastePicker.withClient(gemini),
      CodeTastePicker(),
    ),
    checkedMatrix: osrm.roadDistances,
    isPremium: isPremium,
    reasoner: StopReasoner.withClient(gemini),
  );

  final PlacesRepository places;
  final TastePicker _picker;

  /// Writes the one-line reasons; null means none are written.
  final StopReasoner? reasoner;
  final CachingMatrix _matrix;

  /// Whether the signed-in user is premium (premium users never get featured places).
  final bool Function()? isPremium;
  final Future<List<Restaurant>> Function(String cityId) _restaurants;

  /// The distance cache, exposed for the debug screen and tests.
  CachingMatrix get matrixCache => _matrix;

  late final RouteOptimizer _optimizer = RouteOptimizer(matrix: _matrix.call);
  final Map<String, Future<List<Place>>> _cityPlaces = {};

  /// Forget the cached places and distances (after a re-seed).
  void clearCache() {
    _cityPlaces.clear();
    _matrix.clear();
  }

  @override
  Future<List<Stop>> generatePlan(PlanRequest request) async {
    try {
      return (await generateDetailed(request)).stops;
    } catch (_) {
      return const [];
    }
  }

  @override
  ({List<String> merged, List<String> conflicts}) mergeTastes(
    List<List<String>> memberTastes,
  ) => mergeMemberTastes(memberTastes);

  /// [generatePlan] with everything the debug screen shows. Never throws.
  Future<PlanDebug> generateDetailed(PlanRequest request) async {
    try {
      return await _plan(request, _picker);
    } catch (_) {
      try {
        return await _plan(request, CodeTastePicker());
      } catch (_) {
        return const PlanDebug();
      }
    }
  }

  Future<PlanDebug> _plan(PlanRequest r, TastePicker picker) async {
    final trip = r.trip;
    final cityPlaces = await _loadPlaces(trip.cityId);
    if (cityPlaces.isEmpty) return const PlanDebug();
    List<Restaurant> restaurantRows;
    try {
      restaurantRows = await _restaurants(trip.cityId);
    } catch (error) {
      debugPrint(
        'Planner: featured campaign lookup failed; skipping featured places: $error',
      );
      restaurantRows = const [];
    }
    final activeRestaurants = restaurantRows
        .where((restaurant) => restaurant.isFeaturedNow)
        .toList();
    final activePlaceIds = activeRestaurants
        .map((restaurant) => restaurant.placeId)
        .toSet();
    final currentPlaces = [
      for (final place in cityPlaces)
        if (!place.featured || activePlaceIds.contains(place.id))
          _copyFeatured(place, activePlaceIds.contains(place.id)),
    ];

    // Tastes: the mood tags of an Explore today plan, else the members'
    // (merged), else what the trip already holds.
    final merged = r.moodTags.isNotEmpty
        ? mergeMemberTastes([r.moodTags])
        : mergeMemberTastes(r.memberTastes.isEmpty ? [trip.mergedTastes] : r.memberTastes);
    final tastes = merged.merged.isNotEmpty ? merged.merged : trip.mergedTastes;

    // Premium trips and premium users never get featured places.
    final noFeatured = trip.noFeatured || _premium();
    // Featured places are inserted only by the trusted fit/audience rule
    // below; they are never offered as ordinary picker candidates.
    final usable = [
      for (final p in currentPlaces)
        if (!p.featured) p,
    ];

    final day = DateTime(
      trip.startDate.year,
      trip.startDate.month,
      trip.startDate.day + r.dayIndex,
    );
    final after = r.startAfter;
    final avoid = {
      ...r.avoidPlaceIds,
      if (after != null) after.placeId,
    }.toList();

    final candidates = buildCandidates(
      cityPlaces: usable,
      mergedTastes: tastes,
      avoidPlaceIds: avoid,
      day: day,
      cityCenter: await _cityCenter(trip.cityId),
    );
    if (candidates.isEmpty) return const PlanDebug();

    final pick = await picker.pickWithSource(
      PickRequest(
        candidates: candidates,
        mergedTastes: tastes,
        conflicts: merged.conflicts,
        pace: trip.pace,
      ),
    );
    final byId = {for (final c in candidates) c.place.id: c.place};
    final picked = [for (final id in pick.ids) ?byId[id]];
    if (picked.isEmpty) {
      return PlanDebug(
        source: pick.source,
        fallbackReason: pick.fallbackReason,
        candidatesSent: candidates.length,
        prompt: pick.prompt,
      );
    }

    // "Rebuild from here": start where the kept stop ends, from where it is.
    final startMinute = r.startMinute ??
        (after == null
            ? defaultStartMinute
            : (_minutes(after.startTime) ?? defaultStartMinute) + after.durationMin);
    final anchor = after == null
        ? null
        : cityPlaces.where((p) => p.id == after.placeId).firstOrNull;
    // "From here" (Explore today) wins over the end of a kept stop.
    final startPoint = r.startPoint ?? (anchor == null ? null : latLngFromGeo(anchor.location));

    var route = await _optimizer.optimize(
      places: picked,
      day: day,
      startMinute: startMinute,
      pace: trip.pace,
      startPoint: startPoint,
    );

    // Featured rule: one featured restaurant, only if it fits.
    Place? featured;
    Place? replaced;
    if (!noFeatured) {
      final outcome = await applyFeaturedRule(
        optimizer: _optimizer,
        route: route,
        picked: picked,
        featuredRestaurants: [
          for (final p in currentPlaces)
            if (p.type == PlaceType.restaurant && p.featured && !avoid.contains(p.id)) p,
        ],
        mergedTastes: tastes,
        noFeatured: noFeatured,
        isPremium: false, // already folded into noFeatured above
        day: day,
        pace: trip.pace,
        startMinute: startMinute,
        startPoint: startPoint,
        featuredSlots: {
          for (final restaurant in activeRestaurants)
            restaurant.placeId: restaurant.featuredSlots,
        },
        familyTripEligiblePlaceIds: {
          for (final restaurant in activeRestaurants)
            if (!restaurant.featuredForFamilyTrips ||
                (restaurant.familyFriendly && trip.isFamilyTrip))
              restaurant.placeId,
        },
      );
      route = outcome.route;
      featured = outcome.inserted;
      replaced = outcome.replaced;
    }

    // The time budget: stops that would end after it are dropped (the code
    // decides time, never the model). At least the first stop stays.
    final budget = r.timeBudgetMin;
    if (budget != null && route.stops.isNotEmpty) {
      final limit = startMinute + budget;
      final kept = [
        for (final s in route.stops)
          if (s.leaveMin <= limit) s,
      ];
      final keep = kept.isEmpty ? [route.stops.first] : kept;
      if (keep.length < route.stops.length) {
        route = OptimizedRoute(
          stops: keep,
          droppedPlaceIds: [...route.droppedPlaceIds, for (final s in route.stops.skip(keep.length)) s.place.id],
          notes: route.notes,
        );
      }
    }

    final firstOrder = after == null ? 0 : after.order + 1;
    var stops = [
      for (var i = 0; i < route.stops.length; i++)
        _toStop(
          route.stops[i],
          r.dayIndex,
          firstOrder + i,
          hasPrev: i > 0 || after != null || r.startPoint != null,
        ),
    ];
    // One extra Gemini call for a reason per stop, only when Gemini made the picks.
    var reasons = const <String, String>{};
    String? reasonsFailure;
    if (stops.isNotEmpty) {
      final writer = reasoner;
      if (writer == null) {
        reasonsFailure = 'skipped: no reasoner is set up';
      } else if (pick.source != PickSource.gemini) {
        reasonsFailure = 'skipped: the code picker chose the places (Gemini was forced off or failed)';
      } else {
        final result = await writer.explain(
          stops: route.stops,
          tastes: tastes,
          conflicts: merged.conflicts,
        );
        if (result.hasReasons) {
          reasons = result.reasons;
          stops = [
            for (final s in stops)
              reasons.containsKey(s.placeId)
                  ? attachReason(s, reasons[s.placeId]!)
                  : s,
          ];
        } else {
          reasonsFailure = result.failure;
        }
      }
    }

    return PlanDebug(
      reasons: reasons,
      reasonsFailure: reasonsFailure,
      stops: stops,
      scheduled: route.stops,
      dropped: route.droppedPlaceIds,
      notes: route.notes,
      source: pick.source,
      featuredInserted: featured != null,
      featuredId: featured?.id,
      featuredReplacedId: replaced?.id,
      pickedIds: [for (final p in picked) p.id],
      fallbackReason: pick.fallbackReason,
      candidatesSent: candidates.length,
      prompt: pick.prompt,
    );
  }

  static Stop _toStop(
    ScheduledStop s,
    int dayIndex,
    int order, {
    required bool hasPrev,
  }) {
    final notes = [?s.note, if (s.waitMin > 0) 'Wait ~${s.waitMin} min'];
    return Stop(
      id: '',
      dayIndex: dayIndex,
      order: order,
      placeId: s.place.id,
      placeName: s.place.nameEn,
      startTime: _hm(s.startMin),
      durationMin: s.leaveMin - s.startMin,
      walkMinFromPrev: hasPrev ? s.travelMinFromPrev : null,
      proposedBy: 'ai',
      isFeatured: s.place.featured,
      note: notes.isEmpty ? null : notes.join(' · '),
    );
  }

  Future<List<Place>> _loadPlaces(String cityId) {
    final cached = _cityPlaces[cityId];
    if (cached != null) return cached;
    final load = places.getPlacesInCity(cityId);
    _cityPlaces[cityId] = load;
    load.catchError((Object _) {
      _cityPlaces.remove(cityId); // do not remember a failed read
      return <Place>[];
    });
    return load;
  }

  final Map<String, LatLng?> _centers = {};

  /// The city's centre from its document, or null (no filtering by distance)
  /// when the city is missing or unreadable.
  Future<LatLng?> _cityCenter(String cityId) async {
    if (_centers.containsKey(cityId)) return _centers[cityId];
    try {
      final city = await places.getCity(cityId);
      return _centers[cityId] = city == null
          ? null
          : latLngFromGeo(city.center);
    } catch (_) {
      return null; // not remembered: try again next time
    }
  }

  static Place _copyFeatured(Place place, bool featured) => Place(
    id: place.id,
    cityId: place.cityId,
    nameEn: place.nameEn,
    nameAr: place.nameAr,
    type: place.type,
    eras: place.eras,
    tags: place.tags,
    location: place.location,
    hours: place.hours,
    avgVisitMin: place.avgVisitMin,
    outdoor: place.outdoor,
    ratingAvg: place.ratingAvg,
    ratingCount: place.ratingCount,
    restaurantId: place.restaurantId,
    featured: featured,
    imageUrl: place.imageUrl,
    descriptionEn: place.descriptionEn,
    descriptionAr: place.descriptionAr,
  );

  bool _premium() {
    try {
      return isPremium?.call() ?? false;
    } catch (_) {
      return false;
    }
  }

  static int? _minutes(String? hm) {
    final parts = hm?.split(':');
    if (parts == null || parts.length != 2) return null;
    final h = int.tryParse(parts[0]), m = int.tryParse(parts[1]);
    return h == null || m == null ? null : h * 60 + m;
  }

  static String _hm(int minute) {
    final m = minute % (24 * 60);
    return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
  }
}
