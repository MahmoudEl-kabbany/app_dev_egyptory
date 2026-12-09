import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/services/local_cache.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../../matching/matching_service.dart';
import '../../matching/widgets/taste_sheet.dart';
import '../../safety/data/safety_repository.dart';
import '../../trips/data/trip_repository.dart';
import '../../trips/logic/taste_catalog.dart';
import '../../trips/widgets/place_art.dart';
import '../data/join_request_repository.dart';
import '../logic/public_plan_filter.dart';
import '../widgets/plan_match_card.dart';

/// "Join a trip" (Fig. 7). Public plans in a city, filtered by the hard rules
/// in code, then ranked by Rana's MatchingService.
///  * For you: best match first
///  * All plans: soonest first, no score
///  * Solo travelers: plans with only their organizer so far
class PublicPlansScreen extends StatefulWidget {
  const PublicPlansScreen({super.key, this.cityId});
  final String? cityId;

  @override
  State<PublicPlansScreen> createState() => _PublicPlansScreenState();
}

class _PublicPlansScreenState extends State<PublicPlansScreen> {
  static const _tastesKey = 'joinTastes';

  String? _cityId;
  StreamSubscription<List<Trip>>? _plansSub;
  StreamSubscription<Set<String>>? _blockedSub;
  List<Trip>? _plans;
  Set<String> _blocked = const {};
  List<MatchResult<Trip>> _ranked = const [];
  late List<String> _tastes;
  Object? _error;
  int _rankRun = 0;

  /// Gemini is ranking with new tastes ("Finding your best matches…").
  bool _ranking = false;

  /// The taste sheet opens by itself once per visit, when no tastes are saved.
  bool _askedTastes = false;
  Map<String, String> _cityNames = const {};

  @override
  void initState() {
    super.initState();
    final cached = context.read<LocalCache>().get<List<dynamic>>(LocalCache.settingsBox, _tastesKey);
    _tastes = cached?.cast<String>() ?? const [];
    final uid = context.read<SessionState>().uid;
    if (uid != null) {
      _blockedSub = context.read<SafetyRepository>().watchBlockedBy(uid).listen((b) {
        _blocked = b;
        _rank();
      }, onError: (_) {});
    }
    if (widget.cityId != null) _selectCity(widget.cityId!);
  }

  @override
  void dispose() {
    _plansSub?.cancel();
    _blockedSub?.cancel();
    super.dispose();
  }

  void _selectCity(String cityId) {
    if (cityId == _cityId) return;
    _plansSub?.cancel();
    setState(() {
      _cityId = cityId;
      _plans = null;
      _ranked = const [];
      _error = null;
    });
    _plansSub = context.read<TripRepository>().watchPublicTrips(cityId).listen((p) {
      _plans = p;
      _rank();
    }, onError: (Object e) => setState(() => _error = e));
  }

  List<Trip> _joinable() {
    final me = context.read<SessionState>().user;
    if (me == null || _plans == null) return const [];
    return joinablePlans(plans: _plans!, me: me, blocked: _blocked);
  }

  /// Re-ranks whenever plans, blocks or tastes change. Older runs that finish
  /// late are ignored.
  Future<void> _rank() async {
    final run = ++_rankRun;
    final me = context.read<SessionState>().user;
    final joinable = _joinable();
    if (me == null) return;
    final matching = context.read<MatchingService>();
    try {
      final ranked = await matching.rankPlans(me: me, myTastes: _tastes, plans: joinable);
      if (mounted && run == _rankRun) setState(() => _ranked = sortByScore(ranked));
    } catch (e) {
      if (mounted && run == _rankRun) setState(() => _ranked = [for (final p in joinable) MatchResult(p, 0, '')]);
    } finally {
      if (mounted && run == _rankRun && _ranking) setState(() => _ranking = false);
    }
  }

  /// Rana's "What do you love?" sheet. Saving re-ranks the plans with Gemini.
  Future<List<String>?> _editTastes() async {
    final cache = context.read<LocalCache>();
    final picked = await showTasteSheet(context, cityName: _cityNames[_cityId] ?? '', initial: _tastes.toSet());
    if (picked == null || !mounted) return null;
    await cache.put(LocalCache.settingsBox, _tastesKey, picked);
    if (!mounted) return picked;
    setState(() {
      _tastes = picked;
      _ranking = true;
    });
    _rank();
    return picked;
  }

  /// First visit without tastes: ask before scoring anything.
  void _askTastesOnce() {
    if (_askedTastes || _tastes.isNotEmpty || _cityNames[_cityId] == null) return;
    _askedTastes = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _editTastes();
    });
  }

  Future<void> _request(MatchResult<Trip> m) async {
    final uid = context.read<SessionState>().uid!;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final repo = context.read<JoinRequestRepository>();
    // Tastes were asked when the screen opened; the request carries the
    // score the traveler saw (none when they skipped the tastes).
    final scored = _tastes.isNotEmpty;
    try {
      await repo.sendRequest(
        m.item.id,
        uid,
        matchScore: scored ? m.score : null,
        matchReason: scored && m.reason.isNotEmpty ? m.reason : null,
        tastes: _tastes,
      );
      messenger.showSnackBar(SnackBar(content: Text(l10n.join_requestSent)));
    } catch (e) {
      showErrorSnackBar(messenger, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: SafeArea(
          child: StreamBuilder<List<City>>(
            stream: context.read<PlacesRepository>().watchCities(),
            builder: (context, snap) {
              final cities = snap.data ?? const <City>[];
              if (_cityId == null && cities.isNotEmpty) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted && _cityId == null) _selectCity(cities.first.id);
                });
              }
              final cityNames = {for (final c in cities) c.id: c.name(context.lang)};
              _cityNames = cityNames;
              _askTastesOnce();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.xs, AppSpacing.screen, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (Navigator.of(context).canPop()) const BackButton(),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: Navigator.of(context).canPop() ? 0 : AppSpacing.screen - AppSpacing.xs,
                              top: AppSpacing.sm,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                PosterTitle(l10n.join_title, size: 46, maxLines: 1),
                                Text(
                                  l10n.join_publicPlansIn(cityNames[_cityId] ?? '…'),
                                  style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: CircleIconButton(
                            icon: Icons.language_rounded,
                            size: 44,
                            background: AppColors.skyTint,
                            semanticLabel: l10n.join_filters,
                            onPressed: () => _showFilters(cities),
                          ),
                        ),
                      ],
                    ),
                  ),
                  TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    tabs: [
                      Tab(text: l10n.join_forYou),
                      Tab(text: l10n.join_all),
                      Tab(text: l10n.join_solo),
                    ],
                  ),
                  Expanded(child: _body(cityNames)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// The globe: pick the city and your tastes (tastes drive the match %).
  Future<void> _showFilters(List<City> cities) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => SafeArea(
        child: PosterSheet(
          showHandle: false, // the sheet theme draws the handle
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PosterTitle(ctx.l10n.join_filters, size: 28),
              const SizedBox(height: AppSpacing.md),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final c in cities)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
                        child: CityCircle(
                          name: c.name(ctx.lang),
                          art: artForCity(c.id),
                          selected: c.id == _cityId,
                          onTap: () {
                            _selectCity(c.id);
                            setSheet(() {});
                          },
                        ),
                      ),
                  ],
                ),
              ),
              SectionTitle(
                ctx.l10n.join_myTastes,
                action: TextButton(
                  onPressed: () async {
                    await _editTastes();
                    setSheet(() {});
                  },
                  child: Text(ctx.l10n.join_edit),
                ),
              ),
              Text(
                _tastes.isEmpty ? ctx.l10n.join_pickTastesHint : _tastes.map(TasteCatalog.label).join(' · '),
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _body(Map<String, String> cityNames) {
    if (_error != null) return ErrorView(error: _error);
    if (_plans == null) return const LoadingView();
    final byDate = [..._ranked]..sort((a, b) => a.item.startDate.compareTo(b.item.startDate));
    return TabBarView(
      children: [
        _list(_ranked, cityNames, showScore: true),
        _list(byDate, cityNames, showScore: false),
        _list(_ranked.where((m) => isSoloPlan(m.item)).toList(), cityNames, showScore: true),
      ],
    );
  }

  Widget _list(List<MatchResult<Trip>> items, Map<String, String> cityNames, {required bool showScore}) {
    // Without tastes there is no score to show: nudge instead, on the scored
    // tabs. With tastes: "Finding your best matches…" while Gemini ranks, then
    // the tastes with Edit.
    final Widget? nudge;
    if (!showScore) {
      nudge = null;
    } else if (_tastes.isEmpty) {
      nudge = InfoBanner(
        key: const ValueKey('joinPickTastes'),
        text: context.l10n.join_pickTastesHint,
        icon: Icons.favorite_border,
        actionLabel: context.l10n.join_pick,
        onAction: _editTastes,
      );
    } else if (_ranking) {
      nudge = InfoBanner(key: const ValueKey('joinRanking'), text: context.l10n.matching_ranking, icon: Icons.auto_awesome);
    } else {
      nudge = InfoBanner(
        key: const ValueKey('joinMyTastes'),
        text: _tastes.map(TasteCatalog.label).join(' · '),
        icon: Icons.favorite_rounded,
        actionLabel: context.l10n.join_edit,
        onAction: _editTastes,
      );
    }
    final scored = showScore && _tastes.isNotEmpty;
    if (items.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          if (nudge != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: nudge,
            ),
          EmptyState(message: context.l10n.join_noPlans, icon: Icons.travel_explore),
        ],
      );
    }
    final uid = context.read<SessionState>().uid ?? '';
    final repo = context.read<JoinRequestRepository>();
    final offset = nudge == null ? 0 : 1;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.md),
      itemCount: items.length + offset,
      itemBuilder: (context, index) {
        if (index < offset) {
          return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md), child: nudge);
        }
        final m = items[index - offset];
        return Padding(
          key: ValueKey(m.item.id),
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: StreamBuilder<JoinRequest?>(
            stream: repo.watchMine(m.item.id, uid),
            builder: (context, snap) => PlanMatchCard(
              trip: m.item,
              cityName: cityNames[m.item.cityId] ?? m.item.cityId,
              score: scored ? m.score : null,
              reason: scored ? m.reason : '',
              request: snap.data,
              onRequest: () => _request(m),
              onCancel: () => repo.cancel(m.item.id, uid),
            ),
          ),
        );
      },
    );
  }
}
