import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../join/logic/public_plan_filter.dart';
import '../../trips/data/trip_repository.dart';
import '../../trips/logic/taste_catalog.dart';
import '../gemini_matching_service.dart';
import '../matching_service.dart';

/// Cities with demo public plans (seed/demo_data.json).
const _cities = {'cairo': 'Cairo', 'luxor': 'Luxor', 'giza': 'Giza'};

/// The traveler the tile ranks for: a woman of 29 who speaks English, so
/// every demo plan passes the hard rules (women only, ages 25-40, up to 35).
final demoMe = AppUser(
  uid: 'demo-me',
  displayName: 'Demo traveler',
  gender: Gender.female,
  birthYear: DateTime.now().year - 29,
  nationality: 'EG',
  languages: const ['en'],
);

/// DEBUG tool. Ranks the city's public plans for [demoMe] with the app's
/// [MatchingService] (the same call Join a trip makes) and shows each plan's
/// score and reason, plus whether Gemini, the cache or the fallback answered.
/// English only, no ARB (developer screen).
///
/// Add it to the developer screen (`/dev`) with `const MatchingTesterTile()`.
class MatchingTesterTile extends StatefulWidget {
  const MatchingTesterTile({super.key});

  @override
  State<MatchingTesterTile> createState() => _MatchingTesterTileState();
}

class _MatchingTesterTileState extends State<MatchingTesterTile> {
  String _city = 'cairo';
  final Set<String> _tastes = {'islamic-history', 'fatimid', 'street-food', 'night'};

  bool _busy = false;
  List<MatchResult<Trip>>? _results;
  int _skipped = 0;
  String? _source;
  Duration? _took;
  String? _error;

  Future<void> _run() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final matching = context.read<MatchingService>();
    final trips = context.read<TripRepository>();
    final watch = Stopwatch()..start();
    try {
      final all = await trips.watchPublicTrips(_city).first;
      final joinable = joinablePlans(plans: all, me: demoMe);
      final ranked = await matching.rankPlans(me: demoMe, myTastes: _tastes.toList(), plans: joinable);
      if (!mounted) return;
      setState(() {
        _results = ranked;
        _skipped = all.length - joinable.length;
        _source = matching is GeminiMatchingService ? matching.lastSource?.name : 'stub (STUB_MATCHING)';
        _took = watch.elapsed;
      });
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final results = _results;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Matching tester'),
        AppCard(
          tone: AppCardTone.soft,
          child: Row(
            children: [
              InitialsAvatar(demoMe.displayName),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  '${demoMe.displayName} · woman, ${demoMe.age} · English',
                  style: AppTextStyles.body(lang, weight: FontWeight.w700, color: AppColors.nileNavy),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text('CITY', style: AppTextStyles.label(lang)),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.chipGap,
          children: [
            for (final e in _cities.entries)
              TagChip(label: e.value, tone: TagChipTone.navy, selected: _city == e.key, onTap: () => setState(() => _city = e.key)),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text('TASTES', style: AppTextStyles.label(lang)),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.chipGap,
          runSpacing: AppSpacing.chipGap,
          children: [
            for (final t in TasteCatalog.all)
              TagChip(
                label: t.label,
                dense: true,
                selected: _tastes.contains(t.id),
                onTap: () => setState(() => _tastes.contains(t.id) ? _tastes.remove(t.id) : _tastes.add(t.id)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton('Rank plans', icon: Icons.auto_awesome, loading: _busy, onPressed: _busy ? null : _run),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(_error!, style: AppTextStyles.body(lang, size: 12, color: AppColors.danger)),
        ],
        if (results != null) ...[
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.chipGap,
            runSpacing: AppSpacing.xs,
            children: [
              Pill('Answered by: ${_source ?? '?'}', background: AppColors.skyTint, foreground: AppColors.lapisBlue, dense: true),
              Pill('${_took?.inMilliseconds ?? 0} ms', background: AppColors.skyTint, foreground: AppColors.lapisBlue, dense: true),
              if (_skipped > 0) Pill('$_skipped filtered by hard rules', background: AppColors.goldTint, foreground: AppColors.nileNavy, dense: true),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (results.isEmpty)
            Text('No public plans in ${_cities[_city]}. Run node seed/demo_data.js.', style: AppTextStyles.body(lang, color: AppColors.inkMuted)),
          for (final (i, m) in results.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                tone: i == 0 ? AppCardTone.highlight : AppCardTone.outline,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${i + 1}. ${m.item.title}',
                            style: AppTextStyles.body(lang, size: 15, weight: FontWeight.w800, color: AppColors.nileNavy),
                          ),
                        ),
                        MatchBadge(percent: (m.score * 100).round()),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${m.item.pace.name} pace · ${m.item.mergedTastes.map(tagLabel).join(', ')}',
                      style: AppTextStyles.body(lang, size: 12, color: AppColors.inkMuted),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (m.reason.isEmpty)
                      Text('No reason (fallback score)', style: AppTextStyles.body(lang, size: 12, color: AppColors.hint))
                    else
                      AiCallout(text: m.reason, dense: true),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}
