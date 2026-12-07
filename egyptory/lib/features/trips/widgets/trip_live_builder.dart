import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/state/session_state.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../data/trip_repository.dart';

/// Everything a trip screen needs, kept live.
class TripLive {
  final Trip trip;
  final List<TripMember> members;
  final List<Stop> stops; // all days, ordered by `order`
  final List<Vote> votes;
  final Map<String, Place> places; // the city's places, by id
  final City? city;
  final String uid;

  const TripLive({
    this.city,
    required this.trip,
    required this.members,
    required this.stops,
    required this.votes,
    required this.places,
    required this.uid,
  });

  TripMember? get me => members.where((m) => m.uid == uid).firstOrNull;
  bool get isOrganizer => trip.isOrganizer(uid);
  bool get isMember => trip.memberIds.contains(uid);
  bool get planning => trip.status == TripStatus.planning;
  bool get canEdit => planning && (isOrganizer || (me?.access.canEdit ?? false));
  bool get canVote => planning && (isOrganizer || (me?.access.canVote ?? false));

  List<Stop> stopsOfDay(int day) =>
      stops.where((s) => s.dayIndex == day).toList()..sort((a, b) => a.order.compareTo(b.order));
  String cityName(String lang) => city?.name(lang) ?? trip.cityId;
  List<List<String>> get memberTastes => [for (final m in members) m.tastes];
}

/// Subscribes to the trip, its members, stops and votes (all live) and loads
/// the city's places once, then rebuilds [builder] on every change, so B's
/// edit appears on A's screen instantly.
class TripLiveBuilder extends StatefulWidget {
  const TripLiveBuilder({super.key, required this.tripId, required this.builder});

  final String tripId;
  final Widget Function(BuildContext context, TripLive live) builder;

  @override
  State<TripLiveBuilder> createState() => _TripLiveBuilderState();
}

class _TripLiveBuilderState extends State<TripLiveBuilder> {
  final _subs = <StreamSubscription<dynamic>>[];
  Trip? _trip;
  bool _tripLoaded = false;
  List<TripMember>? _members;
  List<Stop>? _stops;
  List<Vote>? _votes;
  Map<String, Place>? _places;
  City? _city;
  String? _placesCity;
  Object? _error;

  @override
  void initState() {
    super.initState();
    final repo = context.read<TripRepository>();
    void onError(Object e) => setState(() => _error = e);
    _subs
      ..add(
        repo.watchTrip(widget.tripId).listen((t) {
          setState(() {
            _trip = t;
            _tripLoaded = true;
          });
          if (t != null && t.cityId != _placesCity) _loadPlaces(t.cityId);
        }, onError: onError),
      )
      ..add(repo.watchMembers(widget.tripId).listen((m) => setState(() => _members = m), onError: onError))
      ..add(repo.watchStops(widget.tripId).listen((s) => setState(() => _stops = s), onError: onError))
      ..add(repo.watchVotes(widget.tripId).listen((v) => setState(() => _votes = v), onError: onError));
  }

  Future<void> _loadPlaces(String cityId) async {
    _placesCity = cityId;
    try {
      final places = context.read<PlacesRepository>();
      final results = await Future.wait([places.getPlacesInCity(cityId), places.getCity(cityId)]);
      final list = results[0] as List<Place>;
      if (mounted) {
        setState(() {
          _places = {for (final p in list) p.id: p};
          _city = results[1] as City?;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _places = const {});
    }
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<SessionState>().uid ?? '';
    if (_error != null) {
      return Scaffold(appBar: AppBar(), body: ErrorView(error: _error));
    }
    if (_tripLoaded && _trip == null) {
      return Scaffold(appBar: AppBar(), body: const EmptyState(icon: Icons.route_outlined));
    }
    final ready = _trip != null && _members != null && _stops != null && _votes != null && _places != null;
    if (!ready) return const Scaffold(body: LoadingView());
    return widget.builder(
      context,
      TripLive(
        trip: _trip!,
        members: _members!,
        stops: _stops!,
        votes: _votes!,
        places: _places!,
        city: _city,
        uid: uid,
      ),
    );
  }
}
