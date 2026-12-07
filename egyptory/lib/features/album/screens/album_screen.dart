import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../safety/data/safety_repository.dart';
import '../../trips/widgets/place_art.dart';
import '../../trips/widgets/trip_live_builder.dart';
import '../data/photo_repository.dart';
import '../logic/album_filter.dart';
import '../widgets/visibility_sheet.dart';

/// Egyptures album (Photos wireframe, Fig. 12). Tabs All / Group / Only me.
/// Members add photos (downscaled to 1600 px, JPEG 80) with a visibility and
/// an optional place; owners change who can see a photo or delete it; others
/// can report it (Magdy's SafetyRepository; a Cloud Function hides it after
/// enough reports).
class AlbumScreen extends StatefulWidget {
  const AlbumScreen({super.key, required this.tripId, this.picker});
  final String tripId;

  /// Injectable for tests; defaults to the real camera/gallery picker.
  final ImagePicker? picker;

  @override
  State<AlbumScreen> createState() => _AlbumScreenState();
}

class _AlbumScreenState extends State<AlbumScreen> {
  static const _maxPx = 1600.0;
  static const _jpegQuality = 80;

  late final String _uid = context.read<SessionState>().uid ?? '';
  late final Stream<List<TripPhoto>> _shared = context.read<PhotoRepository>().watchTripPhotos(widget.tripId, _uid);
  late final Stream<List<TripPhoto>> _mine = context.read<PhotoRepository>().watchMyPhotos(widget.tripId, _uid);
  final _names = <String, String>{};
  ({int done, int total})? _upload;

  void _loadNames(List<String> uids) {
    final db = context.read<Db>();
    for (final u in uids.where((u) => !_names.containsKey(u))) {
      _names[u] = '…';
      db.publicProfile(u).get().then((s) {
        if (mounted) setState(() => _names[u] = s.data()?.displayName ?? '?');
      });
    }
  }

  /// "Salma, Omar" (everyone but me), for "… and you in this trip".
  List<String> _others(TripLive live) => [
    for (final u in live.trip.memberIds)
      if (u != live.uid) _names[u] ?? '…',
  ];

  Future<void> _addPhotos(TripLive live) async {
    final choice = await showModalBottomSheet<_AddChoice>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddPhotosSheet(live: live, groupNames: _others(live)),
    );
    if (choice == null || !mounted) return;
    final picker = widget.picker ?? ImagePicker();
    final repo = context.read<PhotoRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      final files = choice.source == ImageSource.camera
          ? [
              ?await picker.pickImage(
                source: ImageSource.camera,
                maxWidth: _maxPx,
                maxHeight: _maxPx,
                imageQuality: _jpegQuality,
              ),
            ]
          : await picker.pickMultiImage(maxWidth: _maxPx, maxHeight: _maxPx, imageQuality: _jpegQuality);
      if (files.isEmpty || !mounted) return;
      setState(() => _upload = (done: 0, total: files.length));
      for (final f in files) {
        await repo.upload(
          trip: live.trip,
          ownerUid: live.uid,
          jpegBytes: await f.readAsBytes(),
          visibility: choice.visibility,
          placeId: choice.placeId,
        );
        if (mounted) setState(() => _upload = (done: _upload!.done + 1, total: files.length));
      }
      messenger.showSnackBar(SnackBar(content: Text(l10n.album_uploaded(files.length))));
    } catch (e) {
      showErrorSnackBar(messenger, e);
    } finally {
      if (mounted) setState(() => _upload = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TripLiveBuilder(
      tripId: widget.tripId,
      builder: (context, live) {
        _loadNames(live.trip.memberIds);
        return StreamBuilder<List<TripPhoto>>(
          stream: _shared,
          builder: (context, sharedSnap) => StreamBuilder<List<TripPhoto>>(
            stream: _mine,
            builder: (context, mineSnap) {
              final ready = sharedSnap.hasData && mineSnap.hasData;
              final all = ready
                  ? albumPhotos(AlbumTab.all, shared: sharedSnap.data!, mine: mineSnap.data!)
                  : const <TripPhoto>[];
              return DefaultTabController(
                length: 3,
                child: Scaffold(
                  appBar: AppBar(),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _header(live, all.length),
                      TabBar(
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                        tabs: [
                          Tab(text: l10n.album_all),
                          Tab(text: l10n.album_group),
                          Tab(text: l10n.album_onlyMe),
                        ],
                      ),
                      if (_upload != null) ...[
                        LinearProgressIndicator(value: _upload!.total == 0 ? null : _upload!.done / _upload!.total),
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          child: Text(l10n.album_uploading(_upload!.done, _upload!.total), textAlign: TextAlign.center),
                        ),
                      ],
                      const _Legend(),
                      Expanded(
                        child: sharedSnap.hasError || mineSnap.hasError
                            ? ErrorView(error: sharedSnap.error ?? mineSnap.error)
                            : !ready
                            ? const LoadingView()
                            : TabBarView(
                                children: [
                                  for (final tab in AlbumTab.values)
                                    _grid(live, albumPhotos(tab, shared: sharedSnap.data!, mine: mineSnap.data!)),
                                ],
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

  /// "LUXOR EGYPTURES", "12 photos · 3 travelers" and "+ Add photos".
  Widget _header(TripLive live, int count) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PosterTitle(l10n.album_titleCity(live.cityName(context.lang)), size: 40, maxLines: 1),
                Text(
                  '${l10n.album_photoCount(count)} · ${l10n.trips_memberCount(live.trip.memberIds.length)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: AppButton(
              l10n.album_add,
              icon: Icons.add,
              size: AppButtonSize.compact,
              expand: false,
              onPressed: _upload == null ? () => _addPhotos(live) : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _grid(TripLive live, List<TripPhoto> photos) {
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
        final place = p.placeId == null ? null : live.places[p.placeId];
        final mine = p.ownerId == _uid;
        return _PhotoTile(
          key: ValueKey(p.id),
          photo: p,
          place: place,
          ownerLabel: mine ? context.l10n.album_you : (_names[p.ownerId] ?? '…'),
          onTap: () => showDialog<void>(
            context: context,
            builder: (_) => _PhotoViewer(
              photo: p,
              ownerName: context.read<Db>().publicProfile(p.ownerId).get().then((s) => s.data()?.displayName ?? '?'),
              place: place,
              placeName: place?.name(context.lang),
              groupNames: _others(live),
              isMine: mine,
              uid: _uid,
            ),
          ),
        );
      },
    );
  }
}

/// "Only me · My group · Everyone" icon key above the grid.
class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.sm),
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xs,
        children: [
          for (final v in PhotoVisibility.values)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  visibilityIcon(v),
                  size: 18,
                  color: v == PhotoVisibility.everyone ? AppColors.deepGold : AppColors.lapisBlue,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(visibilityLabel(context, v), style: text),
              ],
            ),
        ],
      ),
    );
  }
}

/// What the "Add photos" sheet returns.
class _AddChoice {
  const _AddChoice(this.source, this.visibility, this.placeId);
  final ImageSource source;
  final PhotoVisibility visibility;
  final String? placeId;
}

class _AddPhotosSheet extends StatefulWidget {
  const _AddPhotosSheet({required this.live, required this.groupNames});
  final TripLive live;
  final List<String> groupNames;

  @override
  State<_AddPhotosSheet> createState() => _AddPhotosSheetState();
}

class _AddPhotosSheetState extends State<_AddPhotosSheet> {
  PhotoVisibility _visibility = PhotoVisibility.group;
  String? _placeId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // the trip's stops, in plan order, once each
    final placeIds = <String>{for (final s in widget.live.stops) s.placeId}.toList();
    String nameOf(String id) =>
        widget.live.places[id]?.name(context.lang) ?? widget.live.stops.firstWhere((s) => s.placeId == id).placeName;
    return SafeArea(
      child: SingleChildScrollView(
        child: PosterSheet(
          showHandle: false, // the sheet theme draws the handle
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PosterTitle(l10n.album_add, size: 28),
              SectionTitle(l10n.album_whoCanSee),
              VisibilityOptions(
                value: _visibility,
                groupNames: widget.groupNames,
                placeName: _placeId == null ? null : nameOf(_placeId!),
                onChanged: (v) => setState(() => _visibility = v),
              ),
              if (placeIds.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String?>(
                  initialValue: _placeId,
                  decoration: InputDecoration(labelText: l10n.album_tagPlace),
                  items: [
                    DropdownMenuItem(value: null, child: Text(l10n.album_noPlace)),
                    for (final id in placeIds) DropdownMenuItem(value: id, child: Text(nameOf(id))),
                  ],
                  onChanged: (v) => setState(() => _placeId = v),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      l10n.album_camera,
                      icon: Icons.photo_camera_outlined,
                      variant: AppButtonVariant.outline,
                      size: AppButtonSize.medium,
                      onPressed: () => Navigator.pop(context, _AddChoice(ImageSource.camera, _visibility, _placeId)),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      l10n.album_gallery,
                      icon: Icons.photo_library_outlined,
                      size: AppButtonSize.medium,
                      onPressed: () => Navigator.pop(context, _AddChoice(ImageSource.gallery, _visibility, _placeId)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

ImageProvider? _imageOf(TripPhoto p) => p.url == null ? null : CachedNetworkImageProvider(p.url!);

/// One photo in the grid: the picture (or the place's art while it loads),
/// its visibility icon, and a navy footer with the place and who took it.
class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    super.key,
    required this.photo,
    required this.place,
    required this.ownerLabel,
    required this.onTap,
  });
  final TripPhoto photo;
  final Place? place;
  final String ownerLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TappablePoster(
    onTap: onTap,
    child: Stack(
      fit: StackFit.expand,
      children: [
        PosterCard(
          height: double.infinity,
          image: _imageOf(photo),
          art: artForPlace(place),
          onTap: onTap,
          topEnd: CircleAvatar(
            radius: 15,
            backgroundColor: AppColors.white,
            child: Icon(
              photo.hidden ? Icons.visibility_off : visibilityIcon(photo.visibility),
              size: 16,
              color: AppColors.nileNavy,
            ),
          ),
          footer: PosterCardFooter(
            title: place?.name(context.lang) ?? photo.caption ?? '',
            trailing: Text(ownerLabel, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppColors.white)),
            opacity: 0.85,
          ),
        ),
        if (photo.hidden)
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0x99000000),
                borderRadius: BorderRadius.circular(AppRadius.poster),
              ),
            ),
          ),
      ],
    ),
  );
}

class _PhotoViewer extends StatelessWidget {
  const _PhotoViewer({
    required this.photo,
    required this.ownerName,
    required this.place,
    required this.placeName,
    required this.groupNames,
    required this.isMine,
    required this.uid,
  });

  final TripPhoto photo;
  final Future<String> ownerName;
  final Place? place;
  final String? placeName;
  final List<String> groupNames;
  final bool isMine;
  final String uid;

  Future<void> _changeVisibility(BuildContext context) async {
    final repo = context.read<PhotoRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final v = await showVisibilitySheet(
      context,
      photo.visibility,
      image: _imageOf(photo),
      art: artForPlace(place),
      placeName: placeName,
      groupNames: groupNames,
    );
    if (v == null || v == photo.visibility) return;
    try {
      await repo.setVisibility(photo.id, v);
      nav.pop();
    } catch (e) {
      showErrorSnackBar(messenger, e);
    }
  }

  Future<void> _delete(BuildContext context) async {
    final repo = context.read<PhotoRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final l10n = context.l10n;
    final ok =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            content: Text(l10n.album_deleteConfirm),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.common_cancel)),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.album_delete)),
            ],
          ),
        ) ??
        false;
    if (!ok) return;
    try {
      await repo.delete(photo);
      nav.pop();
    } catch (e) {
      showErrorSnackBar(messenger, e);
    }
  }

  Future<void> _report(BuildContext context) async {
    final safety = context.read<SafetyRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final l10n = context.l10n;
    final reasons = {
      'inappropriate': l10n.album_reasonInappropriate,
      'privacy': l10n.album_reasonPrivacy,
      'spam': l10n.album_reasonSpam,
    };
    final reason = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: PosterSheet(
          showHandle: false, // the sheet theme draws the handle
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.album_reportReason, style: Theme.of(ctx).textTheme.titleMedium),
              for (final e in reasons.entries)
                // Own Material so the tap ripple shows on the sheet's colour.
                Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.flag_outlined),
                    title: Text(e.value),
                    onTap: () => Navigator.pop(ctx, e.key),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (reason == null) return;
    try {
      await safety.report(reporterUid: uid, type: ReportTargetType.photo, targetId: photo.id, reason: reason);
      nav.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.album_reported)));
    } catch (e) {
      showErrorSnackBar(messenger, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final image = _imageOf(photo);
    return Dialog.fullscreen(
      backgroundColor: AppColors.nileNavy,
      child: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: CircleIconButton(icon: Icons.close_rounded, onPressed: () => Navigator.pop(context)),
              ),
            ),
            Expanded(
              child: InteractiveViewer(
                child: Center(
                  child: image == null
                      ? AspectRatio(aspectRatio: 1, child: PosterArt(style: artForPlace(place)))
                      : Image(image: image, fit: BoxFit.contain),
                ),
              ),
            ),
            PosterSheet(
              showHandle: false, // the sheet theme draws the handle
              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FutureBuilder<String>(
                    future: ownerName,
                    builder: (_, snap) => Text(l10n.album_by(snap.data ?? '…'), style: text.titleMedium),
                  ),
                  Row(
                    children: [
                      Icon(visibilityIcon(photo.visibility), size: 16, color: AppColors.lapisBlue),
                      const SizedBox(width: AppSpacing.xs),
                      Text(visibilityLabel(context, photo.visibility), style: text.bodyMedium),
                      if (placeName != null) Flexible(child: Text(' · $placeName', style: text.bodyMedium)),
                    ],
                  ),
                  if (photo.hidden) Text(l10n.album_hidden, style: text.bodySmall?.copyWith(color: AppColors.danger)),
                  const SizedBox(height: AppSpacing.md),
                  if (isMine)
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            l10n.album_delete,
                            icon: Icons.delete_outline,
                            variant: AppButtonVariant.outline,
                            size: AppButtonSize.medium,
                            onPressed: () => _delete(context),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppButton(
                            l10n.album_whoCanSeeShort,
                            icon: visibilityIcon(photo.visibility),
                            size: AppButtonSize.medium,
                            onPressed: () => _changeVisibility(context),
                          ),
                        ),
                      ],
                    )
                  else
                    AppButton(
                      l10n.album_report,
                      icon: Icons.flag_outlined,
                      variant: AppButtonVariant.outline,
                      size: AppButtonSize.medium,
                      onPressed: () => _report(context),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
