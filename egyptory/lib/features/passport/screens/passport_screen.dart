import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/city_status.dart';
import '../../explore/data/city_themes.dart';
import '../../explore/data/egypt_paths.dart';
import '../../explore/data/places_repository.dart';
import '../../explore/widgets/egypt_map.dart';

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
  Set<String>? _seenCities;
  Set<String> _available = {};
  @override
  void initState() {
    super.initState();
    context.read<PlacesRepository>().availableCityIds().then((ids) {
      if (mounted) setState(() => _available = ids);
    }, onError: (Object _) {});
  }

  final Map<String, Future<String>> _placeNames = {};
  late final _cities = context.read<PlacesRepository>().watchCities();
  late final _markers = context
      .read<Db>()
      .checkIns
      .where('uid', isEqualTo: widget.uid)
      .where('verified', isEqualTo: true)
      .snapshots();
  late final _history = context.read<Db>().visits(widget.uid).orderBy('createdAt', descending: true).snapshots();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: StreamBuilder(
        stream: _cities,
        builder: (context, cities) => StreamBuilder(
          stream: _markers,
          builder: (context, markers) => StreamBuilder(
            stream: _history,
            builder: (context, history) {
              if (cities.hasError || markers.hasError || history.hasError) {
                return ErrorView(error: cities.error ?? markers.error ?? history.error);
              }
              if (!cities.hasData || !markers.hasData || !history.hasData) {
                return const LoadingView();
              }
              final visits = history.data!.docs.map((d) => d.data()).toList();
              final represented = visits.map((v) => v.placeId).toSet();
              final proofs = markers.data!.docs.map((d) => d.data()).toList();
              visits.addAll(proofs.where((v) => !represented.contains(v.placeId)));
              visits.sort((a, b) => (b.createdAt ?? DateTime(1970)).compareTo(a.createdAt ?? DateTime(1970)));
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
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.screen),
                children: [
                  Row(
                    children: [
                      Expanded(child: PosterTitle(context.l10n.passport_title)),
                      Text(context.l10n.passport_progress(count)),
                    ],
                  ),
                  AppProgressBar(value: count / 27),
                  EgyptMap(
                    cities: cities.data!,
                    statuses: resolveCityStatuses(ids, explored: unlocked, available: _available),
                    onSelected: (_) {},
                  ),
                  if (visits.isEmpty) EmptyState(message: context.l10n.passport_empty),
                  if (orderedStamps.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CityPosterCard(
                            name: names[orderedStamps.first.cityId]?.nameEn ?? orderedStamps.first.cityId,
                            secondaryName: names[orderedStamps.first.cityId]?.nameAr,
                            art: PosterArtStyle.temple,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                PosterTitle(
                                  context.l10n.passport_unlocked(
                                    names[orderedStamps.first.cityId]?.nameEn ?? orderedStamps.first.cityId,
                                  ),
                                ),
                                if (orderedStamps.first.createdAt != null)
                                  Text(DateFormat.yMMMd().format(orderedStamps.first.createdAt!)),
                                _GemSuggestion(
                                  key: ValueKey(orderedStamps.first.cityId),
                                  cityId: orderedStamps.first.cityId,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final stamp in orderedStamps)
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Column(
                              children: [
                                CityPosterCard(
                                  name: names[stamp.cityId]?.nameEn ?? stamp.cityId,
                                  secondaryName: names[stamp.cityId]?.nameAr,
                                  art: PosterArtStyle.temple,
                                ),
                                if (stamp.createdAt != null) Text(DateFormat.yMMMd().format(stamp.createdAt!)),
                              ],
                            ),
                          ),
                        if (count < 27) AppCard(child: Text(context.l10n.passport_locked)),
                      ],
                    ),
                  ),
                  SectionTitle(context.l10n.passport_history),
                  for (final visit in visits)
                    ListTile(
                      leading: const Icon(Icons.verified_outlined),
                      title: FutureBuilder<String>(
                        future: _placeNames.putIfAbsent(
                          visit.placeId,
                          () async =>
                              (await context.read<PlacesRepository>().getPlace(visit.placeId))?.nameEn ?? visit.placeId,
                        ),
                        builder: (_, name) => Text(name.data ?? names[visit.cityId]?.nameEn ?? visit.cityId),
                      ),
                      subtitle: Text(
                        [
                          names[visit.cityId]?.nameEn ?? visit.cityId,
                          if (visit.createdAt != null) DateFormat.yMMMd().format(visit.createdAt!),
                          if (visit.simulated) context.l10n.passport_simulated,
                        ].join(' · '),
                      ),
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
      return TextButton(
        onPressed: () => context.push(AppRoutes.place(gem.id)),
        child: Text(context.l10n.passport_gem(gem.nameEn)),
      );
    },
  );
}
