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
import '../../trips/widgets/trip_live_builder.dart';
import '../data/photo_repository.dart';
import '../logic/album_filter.dart';
import '../widgets/visibility_sheet.dart';

/// Egyptures album (Fig. 12). Tabs All / Group / Only me. Members add photos
/// (downscaled to 1600 px, JPEG 80) with a visibility and an optional place;
/// owners change who can see a photo or delete it; others can report it
/// (Magdy's SafetyRepository; a Cloud Function hides it after enough reports).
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
  ({int done, int total})? _upload;

  Future<void> _addPhotos(TripLive live) async {
    final choice = await showModalBottomSheet<_AddChoice>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddPhotosSheet(live: live),
    );
    if (choice == null || !mounted) return;
    final picker = widget.picker ?? ImagePicker();
    final repo = context.read<PhotoRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      final files = choice.source == ImageSource.camera
          ? [?await picker.pickImage(source: ImageSource.camera, maxWidth: _maxPx, maxHeight: _maxPx, imageQuality: _jpegQuality)]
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
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _upload = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TripLiveBuilder(
      tripId: widget.tripId,
      builder: (context, live) => DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text(l10n.album_title),
            bottom: TabBar(tabs: [
              Tab(text: l10n.album_all),
              Tab(text: l10n.album_group),
              Tab(text: l10n.album_onlyMe),
            ]),
          ),
          floatingActionButton: _upload == null
              ? FloatingActionButton.extended(
                  onPressed: () => _addPhotos(live),
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: Text(l10n.album_add),
                )
              : null,
          body: Column(children: [
            if (_upload != null) ...[
              LinearProgressIndicator(value: _upload!.total == 0 ? null : _upload!.done / _upload!.total),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Text(l10n.album_uploading(_upload!.done, _upload!.total)),
              ),
            ],
            Expanded(
              child: StreamBuilder<List<TripPhoto>>(
                stream: _shared,
                builder: (context, sharedSnap) => StreamBuilder<List<TripPhoto>>(
                  stream: _mine,
                  builder: (context, mineSnap) {
                    if (sharedSnap.hasError || mineSnap.hasError) {
                      return ErrorView(error: sharedSnap.error ?? mineSnap.error);
                    }
                    if (!sharedSnap.hasData || !mineSnap.hasData) return const LoadingView();
                    return TabBarView(children: [
                      for (final tab in AlbumTab.values)
                        _grid(live, albumPhotos(tab, shared: sharedSnap.data!, mine: mineSnap.data!)),
                    ]);
                  },
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _grid(TripLive live, List<TripPhoto> photos) {
    if (photos.isEmpty) return EmptyState(message: context.l10n.album_empty, icon: Icons.photo_library_outlined);
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.sm, 96),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: AppSpacing.xs,
        crossAxisSpacing: AppSpacing.xs,
      ),
      itemCount: photos.length,
      itemBuilder: (context, i) {
        final p = photos[i];
        return _PhotoTile(
          key: ValueKey(p.id),
          photo: p,
          onTap: () => showDialog<void>(
            context: context,
            builder: (_) => _PhotoViewer(
              photo: p,
              ownerName: context.read<Db>().publicProfile(p.ownerId).get().then((s) => s.data()?.displayName ?? '?'),
              placeName: p.placeId == null ? null : live.places[p.placeId]?.name(context.lang),
              isMine: p.ownerId == _uid,
              uid: _uid,
            ),
          ),
        );
      },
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
  const _AddPhotosSheet({required this.live});
  final TripLive live;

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
        widget.live.places[id]?.name(context.lang) ??
        widget.live.stops.firstWhere((s) => s.placeId == id).placeName;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PosterTitle(l10n.album_add, size: 26),
            SectionTitle(l10n.album_whoCanSee),
            VisibilityOptions(value: _visibility, onChanged: (v) => setState(() => _visibility = v)),
            if (placeIds.isNotEmpty)
              DropdownButtonFormField<String?>(
                initialValue: _placeId,
                decoration: InputDecoration(labelText: l10n.album_tagPlace),
                items: [
                  DropdownMenuItem(value: null, child: Text(l10n.album_noPlace)),
                  for (final id in placeIds) DropdownMenuItem(value: id, child: Text(nameOf(id))),
                ],
                onChanged: (v) => setState(() => _placeId = v),
              ),
            const SizedBox(height: AppSpacing.lg),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context, _AddChoice(ImageSource.camera, _visibility, _placeId)),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(l10n.album_camera),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(context, _AddChoice(ImageSource.gallery, _visibility, _placeId)),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(l10n.album_gallery),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class _PhotoImage extends StatelessWidget {
  const _PhotoImage({required this.url, this.fit = BoxFit.cover});
  final String? url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: AppColors.lapisTint,
      child: Center(child: Icon(Icons.photo_outlined, color: AppColors.lapisBlue)),
    );
    if (url == null) return placeholder;
    return CachedNetworkImage(
      imageUrl: url!,
      fit: fit,
      placeholder: (_, _) => placeholder,
      errorWidget: (_, _, _) => placeholder,
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({super.key, required this.photo, required this.onTap});
  final TripPhoto photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(fit: StackFit.expand, children: [
            _PhotoImage(url: photo.url),
            if (photo.hidden) const ColoredBox(color: Color(0x99000000)),
            PositionedDirectional(
              top: 4,
              end: 4,
              child: CircleAvatar(
                radius: 12,
                backgroundColor: AppColors.white,
                child: Icon(
                  photo.hidden ? Icons.visibility_off : visibilityIcon(photo.visibility),
                  size: 14,
                  color: AppColors.nileNavy,
                ),
              ),
            ),
          ]),
        ),
      );
}

class _PhotoViewer extends StatelessWidget {
  const _PhotoViewer({
    required this.photo,
    required this.ownerName,
    required this.placeName,
    required this.isMine,
    required this.uid,
  });

  final TripPhoto photo;
  final Future<String> ownerName;
  final String? placeName;
  final bool isMine;
  final String uid;

  Future<void> _changeVisibility(BuildContext context) async {
    final repo = context.read<PhotoRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final v = await showVisibilitySheet(context, photo.visibility);
    if (v == null || v == photo.visibility) return;
    try {
      await repo.setVisibility(photo.id, v);
      nav.pop();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _delete(BuildContext context) async {
    final repo = context.read<PhotoRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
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
      messenger.showSnackBar(SnackBar(content: Text('$e')));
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
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(title: Text(l10n.album_reportReason, style: Theme.of(ctx).textTheme.titleMedium)),
          for (final e in reasons.entries)
            ListTile(leading: const Icon(Icons.flag_outlined), title: Text(e.value), onTap: () => Navigator.pop(ctx, e.key)),
        ]),
      ),
    );
    if (reason == null) return;
    try {
      await safety.report(reporterUid: uid, type: ReportTargetType.photo, targetId: photo.id, reason: reason);
      nav.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.album_reported)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: SafeArea(
        child: Column(children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, color: Colors.white),
            ),
          ),
          Expanded(child: InteractiveViewer(child: Center(child: _PhotoImage(url: photo.url, fit: BoxFit.contain)))),
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              FutureBuilder<String>(
                future: ownerName,
                builder: (_, snap) => Text(l10n.album_by(snap.data ?? '…'), style: text.titleSmall),
              ),
              Row(children: [
                Icon(visibilityIcon(photo.visibility), size: 16),
                const SizedBox(width: AppSpacing.xs),
                Text(visibilityLabel(context, photo.visibility), style: text.bodySmall),
                if (placeName != null) Flexible(child: Text(' · $placeName', style: text.bodySmall)),
              ]),
              if (photo.hidden) Text(l10n.album_hidden, style: text.bodySmall?.copyWith(color: AppColors.danger)),
              const SizedBox(height: AppSpacing.sm),
              if (isMine)
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _delete(context),
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l10n.album_delete),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _changeVisibility(context),
                      icon: Icon(visibilityIcon(photo.visibility)),
                      label: Text(l10n.album_whoCanSee, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ])
              else
                OutlinedButton.icon(
                  onPressed: () => _report(context),
                  icon: const Icon(Icons.flag_outlined),
                  label: Text(l10n.album_report),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}
