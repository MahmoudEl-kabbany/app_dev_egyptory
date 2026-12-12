import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/services/gemini_client.dart';
import '../../../core/services/osrm_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../gemini_planner_service.dart';
import '../planner_service.dart';
import '../stop_reasons.dart';
import '../taste_merger.dart';
import '../taste_picker.dart';

/// Cities with places in the seed.
const _cities = ['luxor', 'cairo', 'giza', 'qena'];

/// DEBUG tool. Plans one day with the real [GeminiPlannerService] and shows
/// every decision: stops, times, taxis, notes, drops, who picked, and whether
/// a featured restaurant was added. English only, no ARB (developer screen).
///
/// Add it to the developer screen (`/dev`) with `const PlannerTesterTile()`.
class PlannerTesterTile extends StatefulWidget {
  const PlannerTesterTile({super.key});

  @override
  State<PlannerTesterTile> createState() => _PlannerTesterTileState();
}

class _PlannerTesterTileState extends State<PlannerTesterTile> {
  String _city = _cities.first;
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  Pace _pace = Pace.medium;
  final Set<String> _tastes = {};
  bool _noFeatured = false;
  bool _premium = false;
  bool _forceCode = false;

  bool _busy = false;
  PlanDebug? _result;
  String? _error;

  /// One service for the life of the tile, so the places and the OSRM distances
  /// stay cached between runs. The toggles are read at run time.
  GeminiPlannerService? _service;

  GeminiPlannerService _planner() => _service ??= GeminiPlannerService(
        places: context.read<PlacesRepository>(),
        matrix: context.read<OsrmService>().roadDistanceMatrix,
        picker: _SwitchPicker(
          () => _forceCode,
          FallbackTastePicker(GeminiTastePicker.withClient(context.read<GeminiClient>()), CodeTastePicker()),
        ),
        isPremium: () => _premium,
        reasoner: StopReasoner.withClient(context.read<GeminiClient>()),
      );

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(today) ? today : _date,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _run() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final trip = Trip(
        id: 'debug',
        cityId: _city,
        title: 'Planner test',
        startDate: _date,
        organizerId: 'debug',
        pace: _pace,
        noFeatured: _noFeatured,
        mergedTastes: _tastes.toList(),
      );
      final result = await _planner().generateDetailed(
        PlanRequest(trip: trip, dayIndex: 0, memberTastes: [_tastes.toList()]),
      );
      if (mounted) setState(() => _result = result);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Planner tester'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            DropdownButton<String>(
              value: _city,
              items: [for (final c in _cities) DropdownMenuItem(value: c, child: Text(c))],
              onChanged: (v) => setState(() => _city = v ?? _city),
            ),
            OutlinedButton(onPressed: _pickDate, child: Text(_dateLabel(_date))),
            SegmentedButton<Pace>(
              showSelectedIcon: false,
              segments: [for (final p in Pace.values) ButtonSegment(value: p, label: Text(p.name))],
              selected: {_pace},
              onSelectionChanged: (s) => setState(() => _pace = s.first),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final e in tasteLabels.entries)
              FilterChip(
                label: Text(e.value),
                selected: _tastes.contains(e.key),
                onSelected: (on) => setState(() => on ? _tastes.add(e.key) : _tastes.remove(e.key)),
              ),
          ],
        ),
        SwitchListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: const Text('Trip: no featured places'),
          value: _noFeatured,
          onChanged: (v) => setState(() => _noFeatured = v),
        ),
        SwitchListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: const Text('User is premium'),
          value: _premium,
          onChanged: (v) => setState(() => _premium = v),
        ),
        SwitchListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: const Text('Force the code picker (skip Gemini)'),
          value: _forceCode,
          onChanged: (v) => setState(() => _forceCode = v),
        ),
        AppButton('Plan this day', onPressed: _busy ? null : _run, loading: _busy),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: SelectableText('Failed: $_error', style: text.bodySmall),
          ),
        if (_result != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: SelectableText(describePlan(_result!), style: text.bodySmall),
          ),
      ],
    );
  }

  static String _dateLabel(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// The report the tile prints. Plain text so it can be selected and pasted.
String describePlan(PlanDebug r) {
  final b = StringBuffer()
    ..writeln('Picked by: ${r.source == PickSource.gemini ? 'Gemini' : 'the code picker'}')
    ..writeln(describeFallback(PickResult(const [], r.source, fallbackReason: r.fallbackReason, candidatesSent: r.candidatesSent, prompt: r.prompt)))
    ..writeln(r.featuredInserted
        ? 'Featured restaurant added: ${r.featuredId}${r.featuredReplacedId == null ? '' : ' (replacing ${r.featuredReplacedId})'}'
        : 'No featured restaurant added')
    ..writeln();
  if (r.scheduled.isEmpty) b.writeln('No stops.');
  for (var i = 0; i < r.scheduled.length; i++) {
    final s = r.scheduled[i];
    final stop = r.stops[i];
    b.writeln('${stop.startTime}  ${s.place.nameEn}  (${s.leaveMin - s.startMin} min)');
    if (i > 0 || stop.walkMinFromPrev != null) {
      b.writeln('    ${s.taxi ? 'taxi' : 'walk'} ${s.travelMinFromPrev} min from the previous stop');
    }
    if (stop.reason != null) b.writeln('    Reason: ${stop.reason}');
    if (stop.note != null) b.writeln('    ${stop.note!.replaceAll('\n', '\n    ')}');
  }
  if (r.scheduled.isNotEmpty) {
    b
      ..writeln()
      ..writeln(r.reasons.isNotEmpty ? 'AI reasons: ${r.reasons.length} of ${r.scheduled.length} stops' : 'AI reasons: none (${r.reasonsFailure ?? 'not requested'})');
    for (final s in r.scheduled) {
      final reason = r.reasons[s.place.id];
      if (reason != null) b.writeln('  ${s.place.nameEn}: $reason');
    }
    b
      ..writeln()
      ..writeln('Totals: travel ${r.totalTravelMin} min · in hot hours ${r.totalHotMin} min · waiting ${r.totalWaitMin} min · area switches ${r.areaSwitches}');
  }
  if (r.dropped.isNotEmpty) {
    b.writeln();
    b.writeln('Dropped:');
    for (final n in r.notes) {
      b.writeln('  $n');
    }
  }
  return b.toString().trimRight();
}

/// Gemini normally; the code picker while the "force code picker" toggle is on.
class _SwitchPicker extends TastePicker {
  _SwitchPicker(this._forceCode, this._normal);

  final bool Function() _forceCode;
  final TastePicker _normal;

  @override
  Future<PickResult> pickWithSource(PickRequest request) async {
    if (!_forceCode()) return _normal.pickWithSource(request);
    final result = (await CodeTastePicker().pickWithSource(request))
        .withDiagnostics(fallbackReason: 'forced (the "force code picker" switch is on)', candidatesSent: request.candidates.length);
    debugPrint(describeFallback(result));
    return result;
  }
}
