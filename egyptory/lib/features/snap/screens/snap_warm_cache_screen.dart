import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../snap_service.dart';

/// OWNER: Rana Ali. Developer tool (/snap/warm): pick a place and generate
/// and cache its English and Arabic narrations, 30 s and Go deeper, for
/// every sub-element, so the demo never waits on Gemini.
class SnapWarmCacheScreen extends StatefulWidget {
  const SnapWarmCacheScreen({super.key});

  @override
  State<SnapWarmCacheScreen> createState() => _SnapWarmCacheScreenState();
}

class _SnapWarmCacheScreenState extends State<SnapWarmCacheScreen> {
  late Future<List<(Place, int)>> _places;

  @override
  void initState() {
    super.initState();
    _places = _load();
  }

  String? _placeId;
  bool _running = false;
  int _done = 0;
  int _ok = 0;
  int _total = 0;

  Future<List<(Place, int)>> _load() async {
    final repo = context.read<PlacesRepository>();
    final (places, counts) = await (repo.getAllPlaces(), repo.subElementCounts()).wait;
    return [for (final p in places) if ((counts[p.id] ?? 0) > 0) (p, counts[p.id]!)]
      ..sort((a, b) => a.$1.nameEn.compareTo(b.$1.nameEn));
  }

  Future<void> _warm(Place place) async {
    if (_running) return;
    final repo = context.read<PlacesRepository>();
    final service = context.read<SnapService>();
    setState(() {
      _placeId = place.id;
      _running = true;
      _done = _ok = _total = 0;
    });
    try {
      final subs = await repo.getSubElements(place.id);
      setState(() => _total = subs.length * 2 * NarrationDepth.values.length);
      for (final s in subs) {
        for (final lang in const ['en', 'ar']) {
          for (final depth in NarrationDepth.values) {
            final r = await service.narrate(subElement: s, lang: lang, depth: depth);
            if (!mounted) return;
            setState(() {
              _done++;
              if (!r.isFallback) _ok++;
            });
          }
        }
      }
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.md, AppSpacing.sm, AppSpacing.screen, 0),
              child: Row(
                children: [
                  BackCircleButton(onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.explore)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      AppTextStyles.upper(context.lang, l10n.snap_warmTitle),
                      style: AppTextStyles.headline(context.lang, size: 30, color: AppColors.nileNavy),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.sm),
              child: Text(l10n.snap_warmIntro, style: AppTextStyles.body(context.lang, size: 13, color: AppColors.inkMuted, height: 1.4)),
            ),
            Expanded(
              child: FutureBuilder<List<(Place, int)>>(
                future: _places,
                builder: (context, snap) {
                  if (snap.hasError) {
                    return ErrorView(error: snap.error, onRetry: () => setState(() => _places = _load()));
                  }
                  if (!snap.hasData) return const LoadingView();
                  final list = snap.data!;
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.lg),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, i) {
                      final (place, count) = list[i];
                      final mine = place.id == _placeId;
                      final status = !mine
                          ? null
                          : _running
                              ? l10n.snap_warmProgress(_done, _total)
                              : l10n.snap_warmResult(_ok, _total);
                      return AppCard(
                        key: ValueKey('warm_${place.id}'),
                        tone: mine ? AppCardTone.highlight : AppCardTone.outline,
                        onTap: _running ? null : () => _warm(place),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(place.nameEn, style: AppTextStyles.body(context.lang, size: 15, weight: FontWeight.w800, color: AppColors.nileNavy)),
                                  Text(l10n.snap_warmThings(count), style: AppTextStyles.body(context.lang, size: 12, color: AppColors.inkMuted)),
                                ],
                              ),
                            ),
                            if (status != null)
                              Pill(status, key: const ValueKey('warmStatus'), background: _running ? AppColors.skyTint : AppColors.sunGold),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
