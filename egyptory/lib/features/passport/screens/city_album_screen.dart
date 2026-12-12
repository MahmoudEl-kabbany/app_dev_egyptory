import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../album/logic/album_filter.dart';
import '../../album/screens/album_screen.dart';
import '../../explore/data/places_repository.dart';
import '../../trips/data/trip_repository.dart';
import '../logic/city_album.dart';

/// "LUXOR EGYPTURES" (Photos.png), opened from a city thumbnail on the
/// Passport: "N photos · M travelers", "+ Add photos", tabs All / Group /
/// Only me, the legend and a two-column grid. Tapping a photo opens the same
/// viewer and "Who can see this photo?" sheet as a trip album.
class CityAlbumScreen extends StatefulWidget {
  const CityAlbumScreen({super.key, required this.cityId});

  final String cityId;

  @override
  State<CityAlbumScreen> createState() => _CityAlbumScreenState();
}

class _CityAlbumScreenState extends State<CityAlbumScreen> {
  late final String _uid = context.read<SessionState>().uid ?? '';
  late final Future<City?> _city = context.read<PlacesRepository>().getCity(widget.cityId);
  late final Future<List<Place>> _places = context.read<PlacesRepository>().getPlacesInCity(widget.cityId);

  // The two queries the rules allow: photos shared with me, and my own.
  late final Stream<List<TripPhoto>> _shared = context
      .read<Db>()
      .photos
      .where('tripMemberIds', arrayContains: _uid)
      .where('hidden', isEqualTo: false)
      .where('visibility', whereIn: [PhotoVisibility.group.name, PhotoVisibility.everyone.name])
      .snapshots()
      .map((q) => q.docs.map((d) => d.data()).toList());
  late final Stream<List<TripPhoto>> _mine = context
      .read<Db>()
      .photos
      .where('ownerId', isEqualTo: _uid)
      .snapshots()
      .map((q) => q.docs.map((d) => d.data()).toList());

  /// My trip in this city, where "+ Add photos" uploads to (a photo belongs to a trip).
  late final Stream<List<Trip>> _trips = context.read<TripRepository>().watchMyTrips(_uid);

  final _names = <String, String>{};

  void _loadNames(Iterable<String> uids) {
    final db = context.read<Db>();
    for (final u in uids.where((u) => !_names.containsKey(u))) {
      _names[u] = '…';
      db.publicProfile(u).get().then((s) {
        if (mounted) setState(() => _names[u] = s.data()?.displayName ?? '?');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FutureBuilder<List<Object?>>(
      future: Future.wait<Object?>([_city, _places]),
      builder: (context, info) {
        final city = info.data?[0] as City?;
        final places = {for (final p in (info.data?[1] as List<Place>? ?? const <Place>[])) p.id: p};
        return StreamBuilder<List<TripPhoto>>(
          stream: _shared,
          builder: (context, sharedSnap) => StreamBuilder<List<TripPhoto>>(
            stream: _mine,
            builder: (context, mineSnap) {
              final ready = info.hasData && sharedSnap.hasData && mineSnap.hasData;
              List<TripPhoto> photosFor(AlbumTab tab) => ready
                  ? cityAlbumPhotos(
                      tab,
                      cityPlaceIds: places.keys.toSet(),
                      shared: sharedSnap.data!,
                      mine: mineSnap.data!,
                    )
                  : const <TripPhoto>[];
              final all = photosFor(AlbumTab.all);
              _loadNames(all.map((p) => p.ownerId));
              return DefaultTabController(
                length: 3,
                child: Scaffold(
                  appBar: AppBar(),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _header(city, all),
                      TabBar(
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                        tabs: [Tab(text: l10n.album_all), Tab(text: l10n.album_group), Tab(text: l10n.album_onlyMe)],
                      ),
                      const AlbumLegend(),
                      Expanded(
                        child: sharedSnap.hasError || mineSnap.hasError
                            ? ErrorView(error: sharedSnap.error ?? mineSnap.error)
                            : !ready
                            ? const LoadingView()
                            : TabBarView(
                                children: [for (final tab in AlbumTab.values) _grid(photosFor(tab), places)],
                              ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _header(City? city, List<TripPhoto> all) {
    final l10n = context.l10n;
    final cityName = city?.name(context.lang) ?? widget.cityId;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PosterTitle(l10n.album_titleCity(cityName), size: 40, maxLines: 1),
                Text(
                  '${l10n.album_photoCount(all.length)} · ${l10n.trips_memberCount(travelerCount(all))}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          StreamBuilder<List<Trip>>(
            stream: _trips,
            builder: (context, snap) {
              final trip = (snap.data ?? const <Trip>[]).where((t) => t.cityId == widget.cityId).firstOrNull;
              if (trip == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: AppButton(
                  l10n.album_add,
                  icon: Icons.add,
                  size: AppButtonSize.compact,
                  expand: false,
                  // Uploading needs a trip; its album already has the whole flow.
                  onPressed: () => context.push(AppRoutes.tripAlbum(trip.id)),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _grid(List<TripPhoto> photos, Map<String, Place> places) {
    if (photos.isEmpty) return EmptyState(message: context.l10n.album_empty, icon: Icons.photo_library_outlined);
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.xs, AppSpacing.screen, AppSpacing.lg),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
      ),
      itemCount: photos.length,
      itemBuilder: (context, i) {
        final p = photos[i];
        final place = p.placeId == null ? null : places[p.placeId];
        final mine = p.ownerId == _uid;
        return AlbumPhotoTile(
          key: ValueKey(p.id),
          photo: p,
          place: place,
          ownerLabel: mine ? context.l10n.album_you : (_names[p.ownerId] ?? '…'),
          onTap: () => showDialog<void>(
            context: context,
            builder: (_) => AlbumPhotoViewer(
              photo: p,
              ownerName: context.read<Db>().publicProfile(p.ownerId).get().then((s) => s.data()?.displayName ?? '?'),
              place: place,
              placeName: place?.name(context.lang),
              groupNames: const [],
              isMine: mine,
              uid: _uid,
            ),
          ),
        );
      },
    );
  }
}
