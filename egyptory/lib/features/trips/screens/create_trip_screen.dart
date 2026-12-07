import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../../planner/planner_service.dart';
import '../data/trip_repository.dart';
import '../widgets/trip_widgets.dart';

/// Plan your trip (Fig. 2): city, dates, days, tastes, pace, premium option.
/// "Generate my plan" creates the trip, asks the planner (Rana) for each
/// day's stops, saves them, and opens the live plan.
class CreateTripScreen extends StatefulWidget {
  const CreateTripScreen({super.key, this.cityId});
  final String? cityId;

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  String? _cityId;
  final _title = TextEditingController();
  DateTime _start = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 1));
  int _days = 1;
  Set<String> _tastes = {};
  Pace _pace = Pace.medium;
  bool _noFeatured = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _cityId = widget.cityId;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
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
        title: _title.text.trim().isEmpty ? '${city.name(context.lang)} trip' : _title.text.trim(),
        startDate: _start,
        dayCount: _days,
        tastes: _tastes.toList(),
        pace: _pace,
        noFeatured: session.isPremium && _noFeatured,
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
            final stops = await planner.generatePlan(PlanRequest(
              trip: trip.copyWith(mergedTastes: merged.merged),
              dayIndex: d,
              memberTastes: [_tastes.toList()],
              avoidPlaceIds: List.of(used),
            ));
            used.addAll(stops.map((s) => s.placeId));
            await repo.replaceStops(id, d, stops);
          }
          if (used.isEmpty) messenger.showSnackBar(SnackBar(content: Text(l10n.trips_noPlacesCity)));
        }
      } catch (e) {
        showErrorSnackBar(messenger, e); // last resort: the trip still opens, without stops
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
    final isPremium = context.watch<SessionState>().isPremium;
    return Scaffold(
      appBar: AppBar(),
      body: StreamBuilder<List<City>>(
        stream: context.read<PlacesRepository>().watchCities(),
        builder: (context, snap) => asyncView(snap, (cities) {
          City? city;
          for (final c in cities) {
            if (c.id == _cityId) city = c;
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              PosterTitle(l10n.trips_planYourTrip(city?.name(context.lang) ?? '…'), maxLines: 2),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: city?.id,
                decoration: InputDecoration(labelText: l10n.trips_chooseCity),
                items: [for (final c in cities) DropdownMenuItem(value: c.id, child: Text(c.name(context.lang)))],
                onChanged: (v) => setState(() => _cityId = v),
              ),
              if (city != null) ...[
                const SizedBox(height: AppSpacing.md),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: PosterHeader(title: city.name(context.lang), height: 140),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              TextField(controller: _title, decoration: InputDecoration(labelText: l10n.trips_titleLabel)),
              const SizedBox(height: AppSpacing.md),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.event),
                    label: Text(MaterialLocalizations.of(context).formatMediumDate(_start)),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Text(l10n.trips_days),
                IconButton(
                  onPressed: _days > 1 ? () => setState(() => _days--) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_days', style: Theme.of(context).textTheme.titleLarge),
                IconButton(
                  onPressed: _days < 7 ? () => setState(() => _days++) : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ]),
              SectionTitle(l10n.trips_yourTastes),
              TastePicker(selected: _tastes, onChanged: (s) => setState(() => _tastes = s)),
              SectionTitle(l10n.trips_pace),
              SegmentedButton<Pace>(
                segments: [
                  ButtonSegment(value: Pace.slow, label: Text(l10n.trips_paceSlow)),
                  ButtonSegment(value: Pace.medium, label: Text(l10n.trips_paceMedium)),
                  ButtonSegment(value: Pace.fast, label: Text(l10n.trips_paceFast)),
                ],
                selected: {_pace},
                onSelectionChanged: (s) => setState(() => _pace = s.first),
              ),
              if (isPremium) ...[
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: SwitchListTile(
                    value: _noFeatured,
                    onChanged: (v) => setState(() => _noFeatured = v),
                    title: Text(l10n.trips_premiumNoFeatured, style: const TextStyle(fontSize: 13)),
                    activeThumbColor: AppColors.sunGold,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: city == null || _busy ? null : () => _generate(city!),
                child: _busy
                    ? Row(mainAxisSize: MainAxisSize.min, children: [
                        const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                        const SizedBox(width: AppSpacing.sm),
                        Text(l10n.trips_generating),
                      ])
                    : Text(l10n.trips_generate),
              ),
              // The AI planner can take up to ~15 s (OSRM + Gemini).
              if (_busy)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(l10n.trips_planningHint,
                      textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                ),
            ],
          );
        }),
      ),
    );
  }
}
