import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/services/local_cache.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../../passport/data/check_in_service.dart';
import '../data/city_status.dart';
import '../data/egypt_paths.dart';
import '../data/featured_cities.dart';
import '../data/places_repository.dart';
import '../data/poster_looks.dart';
import '../today/today_paths.dart';
import '../widgets/city_art_poster.dart';
import '../widgets/egypt_map.dart';
import '../widgets/egypt_map_painter.dart' show MapColors;

/// OWNER: Rana Ali. Egypt map home (Main.png): wordmark, headline, the
/// illustrated map, legend and the featured posters strip.
///
/// The strip shows each city's own poster: the featured cities and every city
/// with places (see featured_cities.dart and poster_looks.dart).
///
/// Status of each city is data-driven (see city_status.dart):
/// explored from `CheckInService.watchUnlockedCityIds`, available from
/// `PlacesRepository.availableCityIds`, otherwise coming soon.
class ExploreHomeScreen extends StatefulWidget {
  const ExploreHomeScreen({super.key});

  /// LocalCache key (settings box): set after the first map tap.
  static const zoomHintSeenKey = 'mapZoomHintSeen';

  @override
  State<ExploreHomeScreen> createState() => _ExploreHomeScreenState();
}

class _ExploreHomeScreenState extends State<ExploreHomeScreen> {
  final GlobalKey<EgyptMapState> _map = GlobalKey();
  late final Stream<List<City>> _cities;
  Stream<Set<String>> _unlocked = const Stream.empty();
  String? _uid;
  late final Future<Map<String, int>> _counts;
  late bool _hintSeen;

  @override
  void initState() {
    super.initState();
    final places = context.read<PlacesRepository>();
    _cities = places.watchCities();
    // Seeded places do not change while the app runs; a failed read means "none yet".
    _counts = places.placeCountsByCity().catchError((Object _) => <String, int>{});
    _hintSeen = context.read<LocalCache>().get<bool>(LocalCache.settingsBox, ExploreHomeScreen.zoomHintSeenKey) ?? false;
  }

  void _onMapTap(String cityId) {
    if (_hintSeen) return;
    setState(() => _hintSeen = true);
    unawaited(context.read<LocalCache>().put(LocalCache.settingsBox, ExploreHomeScreen.zoomHintSeenKey, true));
  }

  /// Explored and available cities open their hub; the rest get a friendly
  /// "Coming soon" sheet. Afterwards the map zooms back out.
  Future<void> _open(String cityId, CityStatus status, String cityName) async {
    if (status == CityStatus.comingSoon) {
      await showModalBottomSheet<void>(
        context: context,
        builder: (ctx) => _ComingSoonSheet(cityName: cityName),
      );
    } else {
      await context.push(AppRoutes.city(cityId));
    }
    if (mounted) unawaited(_map.currentState?.resetZoom());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.lang;
    final name = context.select<SessionState, String>((s) => s.user?.displayName ?? '');
    final photoUrl = context.select<SessionState, String?>((s) => s.user?.photoUrl);
    // The session may still be loading on first build, so follow the uid.
    final uid = context.select<SessionState, String?>((s) => s.uid);
    if (uid != _uid) {
      _uid = uid;
      _unlocked = uid == null ? Stream.value(const <String>{}) : context.read<CheckInService>().watchUnlockedCityIds(uid);
    }
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<City>>(
          stream: _cities,
          initialData: const [],
          builder: (context, citySnap) => StreamBuilder<Set<String>>(
            stream: _unlocked,
            initialData: const {},
            builder: (context, unlockedSnap) => FutureBuilder<Map<String, int>>(
              future: _counts,
              initialData: const {},
              builder: (context, availableSnap) {
                final cities = citySnap.data ?? const <City>[];
                final explored = unlockedSnap.data ?? const <String>{};
                final counts = availableSnap.data ?? const <String, int>{};
                final available = counts.keys.toSet();
                final ids = [for (final g in egyptGovernorates) g.cityId];
                final statuses = resolveCityStatuses(ids, explored: explored, available: available);
                final names = {for (final g in egyptGovernorates) g.cityId: g.nameEn, for (final c in cities) c.id: c.name(lang)};
                final featured = featuredCityIds(counts, cities);
                final cityDocs = {for (final c in cities) c.id: c};
                final govs = {for (final g in egyptGovernorates) g.cityId: g};

                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 14, AppSpacing.screen, 0),
                        child: SizedBox(
                          height: 34,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Flexible so the logo shrinks instead of pushing the avatar
                              // off a narrow phone at large text sizes.
                              Flexible(child: PosterTitle(l10n.appName, size: 30, color: AppColors.nileNavy)),
                              const SizedBox(width: AppSpacing.sm),
                              InitialsAvatar(name, size: 36, photoUrl: photoUrl),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 6, AppSpacing.screen, 0),
                        child: PosterTitle(l10n.explore_title, size: 46, color: AppColors.nileNavy),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                        child: Stack(
                          children: [
                            EgyptMap(
                              key: _map,
                              cities: cities,
                              statuses: statuses,
                              onTap: _onMapTap,
                              onSelected: (id) => _open(id, statuses[id] ?? CityStatus.comingSoon, names[id] ?? id),
                            ),
                            if (!_hintSeen)
                              PositionedDirectional(top: 14, end: 14, child: IgnorePointer(child: Pill(l10n.explore_tapToZoom))),
                            PositionedDirectional(
                              bottom: 14,
                              start: 14,
                              child: GestureDetector(
                                key: const ValueKey('exploreTodayPill'),
                                onTap: () => context.push(exploreTodayPath()),
                                child: Pill(l10n.explore_hubToday, icon: Icons.today_outlined),
                              ),
                            ),
                            PositionedDirectional(
                              bottom: 14,
                              end: 14,
                              child: IgnorePointer(
                                child: Pill(
                                  l10n.explore_explored(exploredCount(ids, explored), ids.length),
                                  background: AppColors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const _Legend(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 10, AppSpacing.screen, 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                l10n.explore_featuredPosters,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.body(lang, size: 14, weight: FontWeight.w800, color: AppColors.nileNavy),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(l10n.explore_dragToBrowse, style: AppTextStyles.body(lang, size: 11, weight: FontWeight.w600, color: AppColors.inkMuted)),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 170,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: featured.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (context, i) {
                            final id = featured[i];
                            final doc = cityDocs[id];
                            return CityArtPoster(
                              key: ValueKey('poster-$id'),
                              name: doc?.nameEn ?? govs[id]?.nameEn ?? id,
                              nameAr: doc?.nameAr ?? govs[id]?.nameAr ?? '',
                              look: posterLookFor(id),
                              countLabel: (counts[id] ?? 0) > 0 ? l10n.explore_hubPlaceCount(counts[id]!) : null,
                              onTap: () => _open(id, statuses[id] ?? CityStatus.comingSoon, names[id] ?? id),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Explored / Available / Coming soon, centred under the map card.
class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = AppTextStyles.body(context.lang, size: 11, weight: FontWeight.w700, color: AppColors.nileNavy);
    Widget item(Color fill, Color ring, double ringWidth, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(shape: BoxShape.circle, color: fill, border: Border.all(color: ring, width: ringWidth)),
            ),
            const SizedBox(width: 5),
            Text(label, style: style),
          ],
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 16,
        runSpacing: 6,
        children: [
          item(AppColors.sunGold, AppColors.nileNavy, 1.5, l10n.explore_legendExplored),
          item(AppColors.white, AppColors.nileNavy, 2, l10n.explore_legendAvailable),
          item(MapColors.land, MapColors.comingSoonRing, 2, l10n.explore_legendComingSoon),
        ],
      ),
    );
  }
}

/// Shown when a governorate has no places yet.
class _ComingSoonSheet extends StatelessWidget {
  const _ComingSoonSheet({required this.cityName});

  final String cityName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: PosterSheet(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 12, AppSpacing.screen, AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            PosterTitle(l10n.explore_comingSoonTitle(cityName), size: 34, color: AppColors.nileNavy),
            const SizedBox(height: 8),
            Text(l10n.explore_comingSoonBody, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.md),
            AppButton(l10n.explore_comingSoonOk, onPressed: () => Navigator.of(context).pop()),
          ],
        ),
      ),
    );
  }
}
