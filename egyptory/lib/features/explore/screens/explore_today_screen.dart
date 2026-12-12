import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../snap/snap_context.dart';
import '../../snap/snap_paths.dart';
import '../../snap/widgets/snap_widgets.dart' show formatDistance;
import '../data/places_repository.dart';
import '../data/poster_looks.dart';
import '../today/today_logic.dart';
import '../today/today_planner.dart';
import '../widgets/place_photo.dart';

/// OWNER: Rana Ali. Explore today (/explore/today): a one-day route from where
/// the traveler stands, by time and mood. It is planned by the trips' own
/// planner ([TodayPlanner]); nothing is saved.
///
/// The start is the simulated spot if one is set, else the device (through
/// [LocationService]). Farther than 25 km from every city, or with no position
/// at all, the traveler picks a city and the day starts at its centre.
class ExploreTodayScreen extends StatefulWidget {
  const ExploreTodayScreen({super.key, this.cityId, this.now});

  /// The city to plan in (from the city hub). Null: the nearest city.
  final String? cityId;

  /// The clock, for tests.
  final DateTime Function()? now;

  @override
  State<ExploreTodayScreen> createState() => _ExploreTodayScreenState();
}

enum _Phase { loading, inputs, planning, result, empty, error }

class _ExploreTodayScreenState extends State<ExploreTodayScreen> {
  late final SimulatedLocation _sim = context.read<SimulatedLocation>();

  _Phase _phase = _Phase.loading;
  List<TodayCity> _cities = const [];
  TodayCity? _city;
  LatLng? _position;
  bool _simulated = false;
  Place? _nearPlace;
  double? _nearMeters;
  late TodayInputs _inputs;
  TodayResult? _result;
  int _run = 0;

  DateTime _now() => (widget.now ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _inputs = TodayInputs(startMinute: defaultTodayStart(_now()));
    _sim.addListener(_readPosition);
    unawaited(_load());
  }

  @override
  void dispose() {
    _sim.removeListener(_readPosition);
    super.dispose();
  }

  TodayStart? get _start {
    final city = _city;
    return city == null ? null : startFor(city: city, position: _position, simulated: _simulated);
  }

  Future<void> _load() async {
    final repo = context.read<PlacesRepository>();
    try {
      final (cities, counts) = await (repo.getCities(), repo.placeCountsByCity()).wait;
      final withPlaces = [for (final c in cities) if ((counts[c.id] ?? 0) > 0) TodayCity.of(c)];
      final byId = {for (final c in cities) c.id: TodayCity.of(c)};
      if (!mounted) return;
      _cities = withPlaces;
      final wanted = widget.cityId;
      if (wanted != null) _city = byId[wanted];
      await _readPosition();
      if (!mounted) return;
      setState(() => _phase = _Phase.inputs);
    } catch (e) {
      debugPrint('Explore today: $e');
      if (mounted) setState(() => _phase = _Phase.error);
    }
  }

  /// Where the traveler is now, the city it falls in and the place the pill names.
  Future<void> _readPosition() async {
    final repo = context.read<PlacesRepository>();
    final pos = await currentSnapPosition(_sim, context.read<LocationService>());
    Place? near;
    double? meters;
    final here = pos.position;
    if (here != null) {
      try {
        final sorted = await repo.placesByDistance(here);
        if (sorted.isNotEmpty) {
          near = sorted.first.$1;
          meters = sorted.first.$2;
        }
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _position = here;
      _simulated = pos.simulated;
      _nearPlace = near;
      _nearMeters = meters;
      // No city from the hub: the nearest one, or none (the traveler picks).
      if (widget.cityId == null && _city == null && here != null) {
        _city = nearestTodayCity(here, _cities)?.city;
      }
    });
  }

  /// Opens the location map; on return the position is read again.
  Future<void> _openMap() async {
    await context.push(SnapPaths.location);
    if (mounted) await _readPosition();
  }

  void _pickCity(TodayCity city) => setState(() {
        _city = city;
        if (_phase == _Phase.empty || _phase == _Phase.error) _phase = _Phase.inputs;
      });

  Future<void> _plan({bool replan = false}) async {
    final city = _city, start = _start;
    if (city == null || start == null) return;
    final run = ++_run;
    final avoid = replan ? (_result?.placeIds ?? const <String>[]) : const <String>[];
    setState(() => _phase = _Phase.planning);
    final result = await context.read<TodayPlanner>().plan(
          TodayRequest(cityId: city.id, start: start, inputs: _inputs, now: _now(), avoidPlaceIds: avoid),
        );
    if (!mounted || run != _run) return;
    setState(() {
      // A replan with nothing else to offer keeps the plan the traveler had.
      if (replan && result.isEmpty && _result != null && !_result!.isEmpty) {
        _phase = _Phase.result;
        return;
      }
      _result = result;
      _phase = result.isEmpty ? _Phase.empty : _Phase.result;
    });
  }

  void _back() => context.canPop() ? context.pop() : context.go(AppRoutes.explore);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.lang;
    final city = _city;
    final inset = MediaQuery.paddingOf(context).top;
    final title = city == null ? l10n.explore_todayTitle : l10n.explore_todayHeader(city.name(lang));
    return Scaffold(
      backgroundColor: AppColors.nileNavy,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 190 + inset,
            child: Stack(
              fit: StackFit.expand,
              children: [
                posterLookFor(city?.id ?? '').scene(),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.nileNavy.withValues(alpha: 0.85), AppColors.nileNavy.withValues(alpha: 0.2)],
                    ),
                  ),
                ),
              ],
            ),
          ),
          PositionedDirectional(top: inset + 16, start: 16, child: BackCircleButton(onPressed: _back)),
          PositionedDirectional(
            top: inset + 64,
            start: AppSpacing.screen,
            end: AppSpacing.screen,
            child: PosterTitle(title, size: 38, color: AppColors.sunGold, maxLines: 2),
          ),
          Positioned.fill(
            top: 150 + inset,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.hero)),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.hero)),
                child: _body(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    final l10n = context.l10n;
    switch (_phase) {
      case _Phase.loading:
        return const LoadingView();
      case _Phase.error:
        return ErrorView(error: null, onRetry: () {
          setState(() => _phase = _Phase.loading);
          unawaited(_load());
        });
      default:
        break;
    }
    const pad = EdgeInsetsDirectional.fromSTEB(AppSpacing.screen, 22, AppSpacing.screen, AppSpacing.lg);
    final children = <Widget>[
      if (_city != null) _locationPill(context),
      if (_city == null) _cityPicker(context, l10n.explore_todayPickCity, _position == null ? l10n.explore_todayLocationUnavailable : l10n.explore_todayPickCityHint),
      if (_city != null) ...[
        const SizedBox(height: AppSpacing.md),
        _inputCard(context),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          l10n.explore_todayPlan,
          key: const ValueKey('todayPlanButton'),
          loading: _phase == _Phase.planning,
          onPressed: _phase == _Phase.planning ? null : _plan,
        ),
      ],
      const SizedBox(height: AppSpacing.md),
      ..._outcome(context),
    ];
    return ListView(key: const ValueKey('todayList'), padding: pad, children: children);
  }

  // ---- location ------------------------------------------------------------

  /// "GPS · place · 120 m (simulated)", or the centre of the city. Tapping
  /// it opens the location map ("Use this spot" / "Walk to").
  Widget _locationPill(BuildContext context) {
    final l10n = context.l10n;
    final start = _start!;
    final place = _nearPlace, meters = _nearMeters;
    final String label;
    if (start.fromHere && place != null && meters != null) {
      final text = _simulated ? l10n.snap_gpsPillSimulated : l10n.snap_gpsPill;
      label = text(place.name(context.lang), formatDistance(l10n, meters));
    } else {
      label = l10n.explore_todayCentre(_city!.name(context.lang));
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: GestureDetector(
        key: const ValueKey('todayLocationPill'),
        onTap: _openMap,
        child: Pill(label, icon: Icons.edit_location_alt_outlined, background: AppColors.skyTint, foreground: AppColors.nileNavy),
      ),
    );
  }

  Widget _cityPicker(BuildContext context, String title, String hint) {
    final lang = context.lang;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      key: const ValueKey('todayCityPicker'),
      children: [
        Text(title, style: text.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(hint, style: text.bodyMedium?.copyWith(color: AppColors.inkMuted)),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.chipGap,
          runSpacing: AppSpacing.chipGap,
          children: [
            for (final c in _cities) TagChip(key: ValueKey('todayCity-${c.id}'), label: c.name(lang), selected: c.id == _city?.id, onTap: () => _pickCity(c)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Align(alignment: AlignmentDirectional.centerStart, child: _mapLink(context)),
      ],
    );
  }

  Widget _mapLink(BuildContext context) => TextButton.icon(
        onPressed: _openMap,
        icon: const Icon(Icons.edit_location_alt_outlined, size: 18, color: AppColors.lapisBlue),
        label: Text(context.l10n.explore_todayOpenMap, style: const TextStyle(color: AppColors.lapisBlue)),
      );

  // ---- inputs --------------------------------------------------------------

  Widget _inputCard(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    String mood(TodayMood m) => switch (m) {
          TodayMood.relaxed => l10n.explore_todayMoodRelaxed,
          TodayMood.foodie => l10n.explore_todayMoodFoodie,
          TodayMood.history => l10n.explore_todayMoodHistory,
          TodayMood.photos => l10n.explore_todayMoodPhotos,
          TodayMood.gems => l10n.explore_todayMoodGems,
        };
    return AppCard(
      key: const ValueKey('todayInputCard'),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.explore_todayLength, style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.chipGap,
            runSpacing: AppSpacing.chipGap,
            children: [
              TagChip(
                key: const ValueKey('todayHalfDay'),
                label: l10n.explore_todayHalfDay,
                selected: _inputs.budgetMin == halfDayMinutes,
                onTap: () => setState(() => _inputs = _inputs.copyWith(budgetMin: halfDayMinutes)),
              ),
              TagChip(
                key: const ValueKey('todayFullDay'),
                label: l10n.explore_todayFullDay,
                selected: _inputs.budgetMin == fullDayMinutes,
                onTap: () => setState(() => _inputs = _inputs.copyWith(budgetMin: fullDayMinutes)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: Text(l10n.explore_todayStartAt, style: text.titleMedium)),
              CircleIconButton(
                key: const ValueKey('todayEarlier'),
                icon: Icons.remove,
                size: 36,
                iconSize: 18,
                semanticLabel: l10n.explore_todayEarlier,
                onPressed: _inputs.startMinute <= todayEarliestStart ? null : () => setState(() => _inputs = _inputs.copyWith(startMinute: stepTodayStart(_inputs.startMinute, -1))),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(clockLabel(_inputs.startMinute), key: const ValueKey('todayStartTime'), style: text.titleLarge),
              ),
              CircleIconButton(
                key: const ValueKey('todayLater'),
                icon: Icons.add,
                size: 36,
                iconSize: 18,
                semanticLabel: l10n.explore_todayLater,
                onPressed: _inputs.startMinute >= todayLatestStart ? null : () => setState(() => _inputs = _inputs.copyWith(startMinute: stepTodayStart(_inputs.startMinute, 1))),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.explore_todayMood, style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.chipGap,
            runSpacing: AppSpacing.chipGap,
            children: [
              for (final m in TodayMood.values)
                TagChip(
                  key: ValueKey('todayMood-${m.name}'),
                  label: mood(m),
                  selected: _inputs.moods.contains(m),
                  onTap: () => setState(() => _inputs = _inputs.toggled(m)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ---- outcome -------------------------------------------------------------

  List<Widget> _outcome(BuildContext context) {
    final l10n = context.l10n;
    switch (_phase) {
      case _Phase.planning:
        return [
          Padding(
            key: const ValueKey('todayPlanning'),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Column(
              children: [
                const LoadingView(),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.explore_todayPlanning, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted)),
              ],
            ),
          ),
        ];
      case _Phase.empty:
        return [
          Column(
            key: const ValueKey('todayEmpty'),
            children: [
              EmptyState(message: l10n.explore_todayNoCandidates, icon: Icons.travel_explore_outlined),
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  spacing: AppSpacing.chipGap,
                  runSpacing: AppSpacing.chipGap,
                  children: [
                    for (final c in _cities)
                      TagChip(key: ValueKey('todayCity-${c.id}'), label: c.name(context.lang), selected: c.id == _city?.id, onTap: () => _pickCity(c)),
                  ],
                ),
              ),
            ],
          ),
        ];
      case _Phase.result:
        return _resultViews(context);
      default:
        return const [];
    }
  }

  List<Widget> _resultViews(BuildContext context) {
    final l10n = context.l10n;
    final result = _result!;
    final text = Theme.of(context).textTheme;
    final city = _city!;
    return [
      Row(
        key: const ValueKey('todayResult'),
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.explore_todayHeader(city.name(context.lang)), style: text.titleLarge),
                const SizedBox(height: 2),
                Text(
                  key: const ValueKey('todayTotals'),
                  l10n.explore_todayTotals(todayDuration(l10n, result.totalMinutes), formatDistance(l10n, result.totalMeters.toDouble())),
                  style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          AppButton(
            l10n.explore_todayReplan,
            key: const ValueKey('todayReplanButton'),
            variant: AppButtonVariant.outline,
            size: AppButtonSize.medium,
            expand: false,
            icon: Icons.autorenew,
            onPressed: _phase == _Phase.planning ? null : () => _plan(replan: true),
          ),
        ],
      ),
      if (result.aiFailed) ...[
        const SizedBox(height: AppSpacing.sm),
        AppCard(key: const ValueKey('todayAiFailed'), tone: AppCardTone.soft, child: Text(l10n.explore_todayAiFailed, style: text.bodySmall)),
      ],
      const SizedBox(height: AppSpacing.sm),
      for (var i = 0; i < result.stops.length; i++) ...[
        _LegPill(stop: result.stops[i], first: i == 0),
        _TimelineRow(stop: result.stops[i], onTap: () => context.push(AppRoutes.place(result.stops[i].place.id))),
      ],
    ];
  }
}

/// "4 h 30 min" / "45 min".
String todayDuration(AppLocalizations l10n, int minutes) {
  if (minutes < 60) return l10n.explore_todayMinutes('$minutes');
  final h = minutes ~/ 60, m = minutes % 60;
  return m == 0 ? l10n.explore_todayHours('$h') : l10n.explore_todayHoursMin('$h', '$m');
}

/// "12 min walk · 900 m" above a stop; for the first stop it says "from you".
class _LegPill extends StatelessWidget {
  const _LegPill({required this.stop, required this.first});

  final TodayStop stop;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final distance = formatDistance(l10n, stop.legMeters.toDouble());
    final minutes = stop.legMinutes;
    final label = first
        ? (stop.legTaxi ? l10n.explore_todayLegFirstTaxi('$minutes', distance) : l10n.explore_todayLegFirstWalk('$minutes', distance))
        : (stop.legTaxi ? l10n.explore_todayLegTaxi('$minutes', distance) : l10n.explore_todayLegWalk('$minutes', distance));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Center(
        child: Pill(
          label,
          icon: stop.legTaxi ? Icons.local_taxi_outlined : Icons.directions_walk,
          background: AppColors.skyTint,
          foreground: AppColors.inkMuted,
          dense: true,
        ),
      ),
    );
  }
}

/// One stop like the Timeline wireframe: time, the place's photo, name, and
/// the AI's one sentence reason (none for a code plan).
class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.stop, this.onTap});

  final TodayStop stop;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final place = stop.place;
    final note = stop.stop.note?.trim();
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            SizedBox(width: 56, child: Text(stop.stop.startTime ?? '', style: text.titleMedium)),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(width: 68, height: 68, child: PlacePhoto(place, card: true)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(child: Text(place.name(context.lang), style: text.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis)),
                      if (stop.stop.isFeatured) ...[const SizedBox(width: AppSpacing.xs), const FeaturedBadge()],
                    ],
                  ),
                  if (stop.hasReason)
                    Text(stop.stop.reason!, maxLines: 3, overflow: TextOverflow.ellipsis, style: text.bodyMedium?.copyWith(color: AppColors.inkMuted)),
                  if (note != null && note.isNotEmpty)
                    Text(note.replaceAll('\n', ' · '), maxLines: 2, overflow: TextOverflow.ellipsis, style: text.bodySmall?.copyWith(color: AppColors.lapisBlue)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
