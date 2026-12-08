import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../core/firestore/converters.dart';
import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/services/local_cache.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../search_normalize.dart';
import '../snap_context.dart';
import '../widgets/snap_widgets.dart';

/// A place that has something to identify, for the location map.
class SnapMapPlace {
  const SnapMapPlace({required this.place, required this.point, required this.things, required this.cityName});

  final Place place;
  final LatLng point;

  /// Number of sub-elements.
  final int things;
  final String cityName;
}

/// What the bottom card says about a position.
typedef SnapSpotStatus = ({SnapMapPlace? nearest, double distance, int things});

/// The nearest place with sub-elements to [p], and how many sub-elements the
/// places within [snapRadiusMeters] have together.
SnapSpotStatus snapSpotStatus(List<SnapMapPlace> places, LatLng p) {
  SnapMapPlace? nearest;
  var best = double.infinity;
  var things = 0;
  for (final m in places) {
    final d = Geo.meters(p, m.point);
    if (d <= snapRadiusMeters) things += m.things;
    if (d < best) {
      best = d;
      nearest = m;
    }
  }
  return (nearest: nearest, distance: best, things: things);
}

/// Points of a circle of [radius] metres around [center], for a dashed line.
List<LatLng> circlePoints(LatLng center, double radius, {int steps = 72}) => [
  for (var i = 0; i <= steps; i++) const Distance().offset(center, radius, i * 360 / steps),
];

/// Soft navy shadow for what floats over the map.
final _mapShadow = [BoxShadow(color: AppColors.nileNavy.withValues(alpha: 0.18), blurRadius: 10, offset: const Offset(0, 3))];

/// OWNER: Rana Ali. Location map (/snap/location): markers for every place
/// with sub-elements, a "you" pin with a dashed 400 m circle, search, a live
/// card and "Use this spot" / "Use my real location" / "Walk to".
/// Reusable by Explore today later.
class SnapLocationScreen extends StatefulWidget {
  const SnapLocationScreen({super.key, this.showTiles = true, this.walkDuration = const Duration(seconds: 5)});

  /// OpenStreetMap tiles (tests turn them off: no network there).
  final bool showTiles;

  /// How long "Walk to" takes.
  final Duration walkDuration;

  @override
  State<SnapLocationScreen> createState() => _SnapLocationScreenState();
}

class _SnapLocationScreenState extends State<SnapLocationScreen> with SingleTickerProviderStateMixin {
  final _map = MapController();
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  late final AnimationController _walk = AnimationController(vsync: this, duration: widget.walkDuration);

  List<SnapMapPlace> _places = const [];
  bool _placesLoaded = false;
  LatLng? _pin;

  /// The pin is only the last saved spot: the GPS may still move it.
  bool _pinIsGuess = false;

  /// Center on the pin as soon as the map is ready.
  bool _centerPending = false;
  LatLng? _real;
  Object? _error;
  bool _mapReady = false;
  LatLng? _walkFrom;
  LatLng? _walkTo;

  @override
  void initState() {
    super.initState();
    _walk.addListener(() {
      final a = _walkFrom, b = _walkTo;
      if (a == null || b == null) return;
      final t = _walk.value;
      setState(() => _pin = LatLng(a.latitude + (b.latitude - a.latitude) * t, a.longitude + (b.longitude - a.longitude) * t));
    });
    _search.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _walk.dispose();
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final repo = context.read<PlacesRepository>();
    final sim = context.read<SimulatedLocation>();
    final location = context.read<LocationService>();
    // The map opens at once: on the simulated spot, the position Snap already
    // read from the device, or else the last spot Snap used (a guess the GPS
    // may correct). With none of them it shows Egypt until the GPS answers.
    final known = sim.position ?? location.lastKnown;
    final saved = readLastSnapSpot(context.read<LocalCache>());
    setState(() {
      _real = location.lastKnown;
      _pin = known ?? saved;
      _pinIsGuess = known == null && saved != null;
    });
    _refreshReal(location);
    try {
      final (places, counts, cities) = await (repo.getAllPlaces(), repo.subElementCounts(), repo.getCities()).wait;
      final cityName = {for (final c in cities) c.id: c.nameEn};
      final list = [
        for (final p in places)
          if ((counts[p.id] ?? 0) > 0)
            SnapMapPlace(place: p, point: latLngFromGeo(p.location), things: counts[p.id]!, cityName: cityName[p.cityId] ?? p.cityId),
      ];
      if (!mounted) return;
      setState(() {
        _places = list;
        _placesLoaded = true;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  /// A fresh device reading: it moves the "you" dot. It also places the pin
  /// when there was none or only a guess the visitor has not moved (Karnak
  /// when there is no reading at all).
  Future<void> _refreshReal(LocationService location) async {
    LatLng? real;
    try {
      real = await location.current().timeout(const Duration(seconds: 8));
    } catch (_) {}
    if (!mounted) return;
    final follow = _pin == null || _pinIsGuess;
    final next = follow ? (real ?? _pin ?? LocationPresets.karnak.position) : _pin!;
    setState(() {
      _real = real ?? _real;
      _pin = next;
      _pinIsGuess = false;
    });
    if (!follow) return;
    if (_mapReady) {
      _map.move(next, _zoom);
    } else {
      _centerPending = true;
    }
  }

  void _onMapReady() {
    _mapReady = true;
    final pin = _pin;
    if (_centerPending && pin != null) _map.move(pin, _zoom);
    _centerPending = false;
  }

  void _movePin(LatLng p) {
    _walk.stop();
    setState(() {
      _pin = p;
      _pinIsGuess = false;
    });
  }

  void _dragPin(DragUpdateDetails d) {
    final pin = _pin;
    if (pin == null || !_mapReady) return;
    final camera = _map.camera;
    _movePin(camera.screenOffsetToLatLng(camera.latLngToScreenOffset(pin) + d.delta));
  }

  List<SnapMapPlace> get _results {
    final q = _search.text;
    if (q.trim().isEmpty) return const [];
    return _places.where((m) => searchMatches(m.place.nameEn, q) || searchMatches(m.place.nameAr, q)).take(5).toList();
  }

  void _pickResult(SnapMapPlace m) {
    final spot = const Distance().offset(m.point, 100, 0); // ~100 m north of it
    _search.clear();
    _searchFocus.unfocus();
    _movePin(spot);
    if (_mapReady) _map.move(spot, 16);
  }

  void _walkToPlace(SnapMapPlace target) {
    final pin = _pin ?? target.point;
    final bearing = Geo.meters(pin, target.point) < 1 ? 180.0 : const Distance().bearing(target.point, pin).toDouble();
    _walkFrom = const Distance().offset(target.point, 1500, bearing);
    _walkTo = const Distance().offset(target.point, 100, bearing);
    _pinIsGuess = false;
    if (_mapReady) {
      _map.move(LatLng((_walkFrom!.latitude + target.point.latitude) / 2, (_walkFrom!.longitude + target.point.longitude) / 2), 14);
    }
    _walk.forward(from: 0);
  }

  void _useSpot() {
    final pin = _pin;
    if (pin == null) return;
    context.read<SimulatedLocation>().set(pin);
    _leave();
  }

  void _useReal() {
    context.read<SimulatedLocation>().clear();
    _leave();
  }

  void _leave() => context.canPop() ? context.pop() : context.go(AppRoutes.snap);

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final pin = _pin;
    return Scaffold(
      backgroundColor: AppColors.skyTint,
      body: _error != null
          ? SafeArea(
              child: ErrorView(
                error: _error,
                onRetry: () {
                  setState(() => _error = null);
                  _load();
                },
              ),
            )
          : Stack(
              children: [
                Positioned.fill(child: _mapView(pin)),
                PositionedDirectional(
                  top: 0,
                  start: 0,
                  end: 0,
                  height: top + 88,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [AppColors.white.withValues(alpha: 0.9), AppColors.white.withValues(alpha: 0)],
                        ),
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(top: top + 12, start: AppSpacing.md, end: AppSpacing.md, child: _searchBar()),
                PositionedDirectional(start: 0, end: 0, bottom: 0, child: pin == null ? _findingCard() : _card(pin)),
              ],
            ),
    );
  }

  Widget _mapView(LatLng? pin) {
    final l10n = context.l10n;
    return FlutterMap(
      mapController: _map,
      options: MapOptions(
        initialCenter: pin ?? _egypt,
        initialZoom: pin == null ? _egyptZoom : _zoom,
        minZoom: 5,
        maxZoom: 18,
        backgroundColor: AppColors.skyTint,
        onTap: (_, p) => _movePin(p),
        onMapReady: _onMapReady,
        interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
      ),
      children: [
        if (widget.showTiles)
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.egyptory.app',
            maxNativeZoom: 18,
            // Light on the tile server: no extra rows around the view.
            keepBuffer: 1,
            panBuffer: 0,
            tileBuilder: (context, tile, _) => ColorFiltered(colorFilter: _lightDesaturated, child: tile),
          ),
        if (pin != null)
          CircleLayer(
            circles: [CircleMarker(point: pin, radius: snapRadiusMeters, useRadiusInMeter: true, color: AppColors.lapisBlue.withValues(alpha: 0.08))],
          ),
        if (pin != null)
          PolylineLayer(
            polylines: [
              Polyline(
                points: circlePoints(pin, snapRadiusMeters),
                color: AppColors.lapisBlue,
                strokeWidth: 2,
                pattern: StrokePattern.dashed(segments: const [8, 6]),
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            for (final m in _places)
              Marker(
                point: m.point,
                width: 160,
                height: 60,
                alignment: const Alignment(0, 0.57),
                child: _PlaceMarker(name: m.place.nameEn),
              ),
            if (_real != null)
              Marker(
                point: _real!,
                width: 18,
                height: 18,
                child: Container(
                  key: const ValueKey('snapRealDot'),
                  decoration: BoxDecoration(
                    color: AppColors.lapisBlue,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 3),
                  ),
                ),
              ),
            // The logo pin, its tip on the spot, over a soft ground shadow.
            if (pin != null)
              Marker(
                point: pin,
                width: 22,
                height: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: AppColors.nileNavy.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(AppRadius.chip)),
                ),
              ),
            if (pin != null)
              Marker(
                point: pin,
                width: _pinSize,
                height: _pinSize,
                alignment: Alignment.topCenter,
                child: Semantics(
                  label: l10n.snap_locYou,
                  child: GestureDetector(
                    key: const ValueKey('snapPin'),
                    onPanUpdate: _dragPin,
                    child: const LogoMark(size: _pinSize),
                  ),
                ),
              ),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.topEnd,
          child: Padding(
            padding: EdgeInsetsDirectional.only(top: MediaQuery.paddingOf(context).top + 64, end: AppSpacing.sm),
            child: Text(l10n.snap_locAttribution, style: AppTextStyles.body(context.lang, size: 10, color: AppColors.inkMuted)),
          ),
        ),
      ],
    );
  }

  /// Zoom on the pin, and the Egypt overview shown until there is one.
  static const double _zoom = 15;
  static const _egypt = LatLng(26.8, 30.8);
  static const double _egyptZoom = 5.6;

  /// The "you" pin (the logo pin; its tip is the position).
  static const double _pinSize = 56;

  /// Light, desaturated tiles leaning to the sky tint, so the gold and navy
  /// markers stand out; water and parks keep a faint colour.
  static const _lightDesaturated = ColorFilter.matrix(<double>[
    0.407, 0.211, 0.039, 0, 80.5, //
    0.096, 0.489, 0.035, 0, 92, //
    0.074, 0.146, 0.327, 0, 115.3, //
    0, 0, 0, 1, 0,
  ]);

  Widget _searchBar() {
    final l10n = context.l10n;
    final results = _results;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: _mapShadow),
              child: BackCircleButton(key: const ValueKey('snapLocBack'), onPressed: _leave),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Container(
                height: 44,
                padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                  border: Border.all(color: AppColors.borderStrong),
                  boxShadow: _mapShadow,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, size: 20, color: AppColors.inkMuted),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: TextField(
                        key: const ValueKey('snapLocSearch'),
                        controller: _search,
                        focusNode: _searchFocus,
                        textAlignVertical: TextAlignVertical.center,
                        style: AppTextStyles.body(context.lang, size: 14, color: AppColors.nileNavy),
                        decoration: InputDecoration(
                          hintText: l10n.snap_locSearch,
                          hintStyle: AppTextStyles.body(context.lang, size: 14, color: AppColors.inkMuted),
                          filled: false,
                          isDense: true,
                          constraints: const BoxConstraints(minHeight: 0),
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (results.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              children: [
                for (final m in results)
                  InkWell(
                    key: ValueKey('snapLocResult_${m.place.id}'),
                    onTap: () => _pickResult(m),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.md, vertical: 10),
                      child: Row(
                        children: [
                          const Icon(Icons.place_outlined, size: 18, color: AppColors.lapisBlue),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              m.place.nameEn,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.body(context.lang, size: 14, weight: FontWeight.w800, color: AppColors.nileNavy),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(m.cityName, style: AppTextStyles.body(context.lang, size: 12, color: AppColors.inkMuted)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// Shown over the Egypt overview until the GPS answers.
  Widget _findingCard() {
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return PosterSheet(
      padding: EdgeInsets.fromLTRB(AppSpacing.screen, 12, AppSpacing.screen, AppSpacing.lg + bottom),
      child: Column(
        key: const ValueKey('snapLocFinding'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AppTextStyles.upper(context.lang, l10n.snap_locTitle), style: AppTextStyles.label(context.lang)),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(child: Text(AppTextStyles.upper(context.lang, l10n.snap_locFinding), style: AppTextStyles.poster(context, size: 30))),
              const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, strokeCap: StrokeCap.round)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.snap_locFindingHint, style: AppTextStyles.body(context.lang, size: 13, color: AppColors.inkMuted)),
        ],
      ),
    );
  }

  Widget _card(LatLng pin) {
    final l10n = context.l10n;
    final s = snapSpotStatus(_places, pin);
    final nearest = s.nearest;
    final found = nearest != null && s.distance <= snapRadiusMeters;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return PosterSheet(
      padding: EdgeInsets.fromLTRB(20, 12, 20, AppSpacing.md + bottom),
      child: Column(
        key: const ValueKey('snapLocCard'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AppTextStyles.upper(context.lang, l10n.snap_locTitle), style: AppTextStyles.label(context.lang)),
          const SizedBox(height: AppSpacing.xs),
          Text(
            AppTextStyles.upper(
              context.lang,
              !_placesLoaded
                  ? l10n.common_loading
                  : found
                  ? l10n.snap_locFound(nearest.place.nameEn, formatDistance(l10n, s.distance))
                  : l10n.snap_locNothing,
            ),
            key: const ValueKey('snapLocHeadline'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.poster(context, size: 30),
          ),
          if (_placesLoaded && (found || nearest != null)) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: found
                  ? Pill(
                      l10n.snap_locThings(s.things),
                      key: const ValueKey('snapLocSub'),
                      icon: Icons.photo_camera_outlined,
                      background: AppColors.goldLight,
                      foreground: AppColors.nileNavy,
                    )
                  : Pill(
                      l10n.snap_locNearest(nearest.place.nameEn, formatDistance(l10n, s.distance)),
                      key: const ValueKey('snapLocSub'),
                      icon: Icons.near_me_outlined,
                      background: AppColors.skyTint,
                      foreground: AppColors.nileNavy,
                    ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          AppButton(l10n.snap_locUseSpot, key: const ValueKey('snapLocUse'), onPressed: _useSpot),
          if (nearest != null) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              l10n.snap_locWalkTo(nearest.place.nameEn),
              key: const ValueKey('snapLocWalk'),
              icon: Icons.directions_walk_rounded,
              variant: AppButtonVariant.navy,
              size: AppButtonSize.medium,
              onPressed: () => _walkToPlace(nearest),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            l10n.snap_locUseReal,
            key: const ValueKey('snapLocReal'),
            icon: Icons.my_location_rounded,
            variant: AppButtonVariant.outline,
            size: AppButtonSize.medium,
            onPressed: _useReal,
          ),
        ],
      ),
    );
  }
}

/// A navy badge with a gold temple, and the place's name on a white pill
/// under it.
class _PlaceMarker extends StatelessWidget {
  const _PlaceMarker({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.nileNavy,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.white, width: 2),
          boxShadow: _mapShadow,
        ),
        child: const Icon(Icons.account_balance_rounded, size: 14, color: AppColors.sunGold),
      ),
      const SizedBox(height: 3),
      Flexible(
        child: DecoratedBox(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.chip), boxShadow: _mapShadow),
          child: Pill(name, dense: true, background: AppColors.white, foreground: AppColors.nileNavy),
        ),
      ),
    ],
  );
}
