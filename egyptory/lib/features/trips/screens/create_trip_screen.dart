import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../../planner/planner_service.dart';
import '../../profile/widgets/profile_avatar.dart';
import '../data/trip_repository.dart';
import '../widgets/place_art.dart';
import '../widgets/trip_widgets.dart';

/// Plan your trip (PlanTrip wireframe, Fig. 2): city poster, days and group,
/// everyone's tastes, pace, the premium "no featured places" option.
/// "Generate my plan" creates the trip, asks the planner (Rana) for each
/// day's stops, saves them as they are, and opens the live plan.
class CreateTripScreen extends StatefulWidget {
  const CreateTripScreen({super.key, this.cityId});
  final String? cityId;

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  static const _maxDays = 7;

  String? _cityId;
  DateTime _start = DateUtils.dateOnly(DateTime.now())
      .add(const Duration(days: 1));
  int _days = 1;
  Set<String> _tastes = {};
  Pace _pace = Pace.medium;
  bool _noFeatured = false;
  bool _isFamilyTrip = false;
  bool _busy = false;

  /// Set when Generate is tapped before a city is chosen: the city picker
  /// gets a red ring and a hint until a city is picked.
  bool _cityError = false;

  @override
  void initState() {
    super.initState();
    _cityId = widget.cityId;
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _start = picked);
  }

  Future<void> _generate(City city) async {
    final session = context.read<SessionState>();
    final repo = context.read<TripRepository>();
    final planner = context.read<PlannerService>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final router = GoRouter.of(context);
    setState(() => _busy = true);
    try {
      final id = await repo.createTrip(
        organizerUid: session.uid!,
        cityId: city.id,
        title: '${city.name(context.lang)} trip', // renamed in Trip settings
        startDate: _start,
        dayCount: _days,
        tastes: _tastes.toList(),
        pace: _pace,
        noFeatured: session.isPremium && _noFeatured,
        isFamilyTrip: _isFamilyTrip,
        languages: session.user?.languages ?? const [],
      );
      try {
        final trip = await repo.getTrip(id);
        if (trip != null) {
          final merged = planner.mergeTastes([_tastes.toList()]);
          // Places used on earlier days, so day 2+ doesn't repeat them.
          final used = <String>[];
          for (var d = 0; d < _days; d++) {
            // The planner sets real times (hours, meals, taxi hops): saved as
            // is, never retimed. It returns [] rather than throwing.
            final stops = await planner.generatePlan(
              PlanRequest(
                trip: trip.copyWith(mergedTastes: merged.merged),
                dayIndex: d,
                memberTastes: [_tastes.toList()],
                avoidPlaceIds: List.of(used),
              ),
            );
            used.addAll(stops.map((s) => s.placeId));
            await repo.replaceStops(id, d, stops, editedBy: session.uid);
          }
          if (used.isEmpty) {
            messenger.showSnackBar(
              SnackBar(content: Text(l10n.trips_noPlacesCity)),
            );
          }
        }
      } catch (e) {
        showErrorSnackBar(
          messenger,
          e,
        ); // last resort: the trip still opens, without stops
      }
      router.pushReplacement(AppRoutes.trip(id));
    } catch (e) {
      showErrorSnackBar(messenger, e);
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = context.watch<SessionState>();
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<City>>(
          stream: context.read<PlacesRepository>().watchCities(),
          builder: (context, snap) => asyncView(snap, (cities) {
            City? city;
            for (final c in cities) {
              if (c.id == _cityId) city = c;
            }
            final cityName = city?.name(context.lang);
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      AppSpacing.md,
                      AppSpacing.screen,
                      AppSpacing.md,
                    ),
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: BackCircleButton(
                          onPressed: () => context.canPop()
                              ? context.pop()
                              : context.go(AppRoutes.trips),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: PosterTitle(
                              cityName == null
                                  ? l10n.trips_planTrip
                                  : l10n.trips_planYourTrip(cityName),
                              size: 46,
                              maxLines: 2,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.md),
                            child: Pill(
                              l10n.trips_stepOf(1, 2),
                              background: AppColors.skyTint,
                              foreground: AppColors.lapisBlue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (widget.cityId == null) ...[
                        _CityPicker(
                          cities: cities,
                          selected: _cityId,
                          error: _cityError,
                          onSelected: (id) => setState(() {
                            _cityId = id;
                            _cityError = false;
                          }),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      if (city != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.poster),
                          child: PosterHeader(
                            title: city.name(context.lang),
                            height: 140,
                            titleSize: 44,
                            art: artForCity(city.id),
                          ),
                        ),
                      SectionTitle(l10n.trips_daysAndGroup),
                      Row(
                        children: [
                          Expanded(
                            child: DaysStepper(
                              days: _days,
                              max: _maxDays,
                              onChanged: (v) => setState(() => _days = v),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: _GroupPill(
                              uid: session.uid,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TagChip(
                          label: l10n.trips_familyTrip,
                          selected: _isFamilyTrip,
                          onTap: () =>
                              setState(() => _isFamilyTrip = !_isFamilyTrip),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: AppButton(
                          l10n.trips_startsOn(
                            DateFormat('EEE d MMM').format(_start),
                          ),
                          onPressed: _pickDate,
                          icon: Icons.event_outlined,
                          variant: AppButtonVariant.outline,
                          size: AppButtonSize.compact,
                          expand: false,
                        ),
                      ),
                      SectionTitle(l10n.trips_everyonesTastes),
                      TastePicker(
                        selected: _tastes,
                        onChanged: (s) => setState(() => _tastes = s),
                      ),
                      SectionTitle(l10n.trips_pace),
                      SegmentedPill<Pace>(
                        background: AppColors.skyTint,
                        items: [
                          SegmentedItem(
                            value: Pace.slow,
                            label: l10n.trips_paceSlow,
                          ),
                          SegmentedItem(
                            value: Pace.medium,
                            label: l10n.trips_paceMedium,
                          ),
                          SegmentedItem(
                            value: Pace.fast,
                            label: l10n.trips_paceFast,
                          ),
                        ],
                        value: _pace,
                        onChanged: (p) => setState(() => _pace = p),
                      ),
                      if (session.isPremium) ...[
                        const SizedBox(height: AppSpacing.md),
                        AppCard(
                          tone: AppCardTone.soft,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.trips_premiumNoFeatured,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              Switch(
                                value: _noFeatured,
                                onChanged: (v) =>
                                    setState(() => _noFeatured = v),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    0,
                    AppSpacing.screen,
                    AppSpacing.md,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppButton(
                        l10n.trips_generate,
                        // Stays tappable without a city so the user learns
                        // what's missing (the picker turns red) instead of
                        // facing a greyed-out button.
                        onPressed: _busy
                            ? null
                            : city == null
                            ? () => setState(() => _cityError = true)
                            : () => _generate(city!),
                        loading: _busy,
                      ),
                      // The AI planner can take up to ~15 s (OSRM + Gemini).
                      if (_busy)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: Text(
                            l10n.trips_planningHint,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

/// City circles, shown when the screen was opened without a city.
class _CityPicker extends StatelessWidget {
  const _CityPicker({
    required this.cities,
    required this.selected,
    required this.onSelected,
    this.error = false,
  });
  final List<City> cities;
  final String? selected;
  final ValueChanged<String> onSelected;

  /// Red ring + "Choose a city first" after Generate was tapped without one.
  final bool error;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: error ? AppColors.danger.withValues(alpha: 0.06) : null,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: error ? AppColors.danger : Colors.transparent,
            width: 2,
          ),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final c in cities)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
                  child: CityCircle(
                    name: c.name(context.lang),
                    art: artForCity(c.id),
                    selected: c.id == selected,
                    onTap: () => onSelected(c.id),
                  ),
                ),
            ],
          ),
        ),
      ),
      if (error)
        Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.xs,
            left: AppSpacing.sm,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 18,
                color: AppColors.danger,
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  context.l10n.trips_chooseCityFirst,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

/// "R S O + invite" pill. Friends are invited from the plan once it exists.
class _GroupPill extends StatelessWidget {
  const _GroupPill({required this.uid});
  final String? uid;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.skyTint,
    borderRadius: BorderRadius.circular(AppRadius.chip),
    child: InkWell(
      borderRadius: BorderRadius.circular(AppRadius.chip),
      onTap: () => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.trips_inviteAfter))),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 10,
        ),
        child: Row(
          children: [
            ProfileAvatar(uid: uid, size: 30),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                context.l10n.trips_invitePlus,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(color: AppColors.lapisBlue),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
