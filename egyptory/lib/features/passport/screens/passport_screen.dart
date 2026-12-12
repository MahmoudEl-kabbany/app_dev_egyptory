import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/city_status.dart';
import '../../explore/data/city_themes.dart';
import '../../explore/data/egypt_paths.dart';
import '../../explore/data/places_repository.dart';
import '../../explore/widgets/egypt_map.dart';
import '../passport_routes.dart';
import '../widgets/passport_widgets.dart';

class PassportScreen extends StatelessWidget {
  const PassportScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final uid = context.watch<SessionState>().uid;
    if (uid == null) return const SizedBox.shrink();
    return _Passport(key: ValueKey(uid), uid: uid);
  }
}

class _Passport extends StatefulWidget {
  const _Passport({super.key, required this.uid});
  final String uid;
  @override
  State<_Passport> createState() => _PassportState();
}

class _PassportState extends State<_Passport> {
  final GlobalKey<EgyptMapState> _map = GlobalKey();
  Set<String>? _seenCities;
  Set<String> _available = {};
  @override
  void initState() {
    super.initState();
    context.read<PlacesRepository>().availableCityIds().then((ids) {
      if (mounted) setState(() => _available = ids);
    }, onError: (Object _) {});
  }

  late final _cities = context.read<PlacesRepository>().watchCities();
  late final _markers = context
      .read<Db>()
      .checkIns
      .where('uid', isEqualTo: widget.uid)
      .where('verified', isEqualTo: true)
      .snapshots();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: StreamBuilder(
        stream: _cities,
        builder: (context, cities) => StreamBuilder(
          stream: _markers,
          builder: (context, markers) => Builder(
            builder: (context) {
              if (cities.hasError || markers.hasError) {
                return ErrorView(error: cities.error ?? markers.error);
              }
              if (!cities.hasData || !markers.hasData) {
                return const LoadingView();
              }
              final proofs = markers.data!.docs.map((d) => d.data()).toList();
              final unlocked = proofs.map((v) => v.cityId).toSet();
              final ids = egyptGovernorates.map((g) => g.cityId).toList();
              final names = {for (final c in cities.data!) c.id: c};
              final count = exploredCount(ids, unlocked);
              if (_seenCities != null && unlocked.difference(_seenCities!).isNotEmpty) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) HapticFeedback.mediumImpact();
                });
              }
              _seenCities = unlocked;
              final stamps = [...proofs]
                ..sort((a, b) => (a.createdAt ?? DateTime(1970)).compareTo(b.createdAt ?? DateTime(1970)));
              final stampCities = <String>{};
              final orderedStamps = stamps.where((s) => stampCities.add(s.cityId)).toList().reversed.toList();
              final latest = orderedStamps.firstOrNull;
              final latestName = latest == null ? '' : (names[latest.cityId]?.nameEn ?? latest.cityId);
              final lockedCount = math.min(2, ids.length - count);
              return ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.lg),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: PosterTitle(context.l10n.passport_title, size: 46, maxLines: 1)),
                      PassportCount(count: count, total: ids.length),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppProgressBar(value: count / ids.length),
                  const SizedBox(height: AppSpacing.md),
                  PassportMapCard(
                    mapKey: _map,
                    cities: cities.data!,
                    statuses: resolveCityStatuses(ids, explored: unlocked, available: _available),
                    onSelected: (_) => _map.currentState?.resetZoom(),
                  ),
                  if (latest == null)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.md),
                      child: EmptyState(message: context.l10n.passport_empty),
                    )
                  else
                    Transform.translate(
                      offset: const Offset(-4, -AppSpacing.lg),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          StampCard(
                            cityId: latest.cityId,
                            name: latestName,
                            nameAr: names[latest.cityId]?.nameAr ?? '',
                            visited: latest.createdAt,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                PosterTitle(context.l10n.passport_unlocked(latestName), size: 34, maxLines: 2),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  context.l10n.explore_passportStampLine,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                _GemSuggestion(key: ValueKey(latest.cityId), cityId: latest.cityId),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final stamp in orderedStamps)
                        PassportThumb(
                          key: ValueKey('album-${stamp.cityId}'),
                          cityId: stamp.cityId,
                          name: names[stamp.cityId]?.nameEn ?? stamp.cityId,
                          onTap: () => context.push(passportAlbumPath(stamp.cityId)),
                        ),
                      for (var i = 0; i < lockedCount; i++) const LockedThumb(),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _GemSuggestion extends StatefulWidget {
  const _GemSuggestion({super.key, required this.cityId});
  final String cityId;
  @override
  State<_GemSuggestion> createState() => _GemSuggestionState();
}

class _GemSuggestionState extends State<_GemSuggestion> {
  late final Future<List<Place>> _places = context.read<PlacesRepository>().getPlacesInCity(widget.cityId);
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Place>>(
    future: _places,
    builder: (context, snapshot) {
      final gem = snapshot.data?.where(isHiddenGem).firstOrNull;
      if (gem == null) return const SizedBox.shrink();
      return AppButton(
        context.l10n.passport_gem(gem.nameEn),
        size: AppButtonSize.compact,
        onPressed: () => context.push(AppRoutes.place(gem.id)),
      );
    },
  );
}
