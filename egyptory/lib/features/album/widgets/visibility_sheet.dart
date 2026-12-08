import 'package:flutter/material.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';

IconData visibilityIcon(PhotoVisibility v) => switch (v) {
  PhotoVisibility.onlyMe => Icons.lock_outline,
  PhotoVisibility.group => Icons.groups_2_outlined,
  PhotoVisibility.everyone => Icons.public,
};

String visibilityLabel(BuildContext context, PhotoVisibility v) => switch (v) {
  PhotoVisibility.onlyMe => context.l10n.album_onlyMe,
  PhotoVisibility.group => context.l10n.album_visGroup,
  PhotoVisibility.everyone => context.l10n.album_visEveryone,
};

/// The three visibility choices as option cards (Photos wireframe).
/// [groupNames] fills "Salma, Omar and you in this trip"; [placeName] fills
/// "Shown on the Karnak place page".
class VisibilityOptions extends StatelessWidget {
  const VisibilityOptions({
    super.key,
    required this.value,
    required this.onChanged,
    this.groupNames = const [],
    this.placeName,
  });

  final PhotoVisibility value;
  final ValueChanged<PhotoVisibility> onChanged;
  final List<String> groupNames;
  final String? placeName;

  String _hint(BuildContext context, PhotoVisibility v) {
    final l10n = context.l10n;
    return switch (v) {
      PhotoVisibility.onlyMe => l10n.album_visOnlyMeHint,
      PhotoVisibility.group =>
        groupNames.isEmpty ? l10n.album_visGroupHint : l10n.album_visGroupNames(groupNames.join(', ')),
      PhotoVisibility.everyone =>
        placeName == null ? l10n.album_visEveryoneHint : l10n.album_visEveryonePlace(placeName!),
    };
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final v in PhotoVisibility.values)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: OptionCard(
            icon: visibilityIcon(v),
            title: visibilityLabel(context, v),
            subtitle: _hint(context, v),
            selected: v == value,
            size: OptionCardSize.compact,
            onTap: () => onChanged(v),
          ),
        ),
    ],
  );
}

/// "Who can see this photo?" with the photo's thumbnail and its tag, three
/// option cards and Save. Returns the choice, or null if dismissed.
Future<PhotoVisibility?> showVisibilitySheet(
  BuildContext context,
  PhotoVisibility current, {
  ImageProvider? image,
  PosterArtStyle art = PosterArtStyle.nile,
  String? placeName,
  List<String> groupNames = const [],
}) => showModalBottomSheet<PhotoVisibility>(
  context: context,
  isScrollControlled: true,
  builder: (ctx) {
    var choice = current;
    return StatefulBuilder(
      builder: (ctx, setState) => SafeArea(
        child: SingleChildScrollView(
          child: PosterSheet(
            showHandle: false, // the sheet theme draws the handle
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    PosterThumb(size: 56, image: image, art: art),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PosterTitle(ctx.l10n.album_whoCanSee, size: 28, maxLines: 2),
                          Text(
                            placeName == null ? ctx.l10n.album_untagged : ctx.l10n.album_tagged(placeName),
                            style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                VisibilityOptions(
                  value: choice,
                  groupNames: groupNames,
                  placeName: placeName,
                  onChanged: (v) => setState(() => choice = v),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(ctx.l10n.common_save, onPressed: () => Navigator.pop(ctx, choice)),
              ],
            ),
          ),
        ),
      ),
    );
  },
);
