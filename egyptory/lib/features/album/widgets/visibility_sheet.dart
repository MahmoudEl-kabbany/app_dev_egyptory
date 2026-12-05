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

String _hint(BuildContext context, PhotoVisibility v) => switch (v) {
      PhotoVisibility.onlyMe => context.l10n.album_visOnlyMeHint,
      PhotoVisibility.group => context.l10n.album_visGroupHint,
      PhotoVisibility.everyone => context.l10n.album_visEveryoneHint,
    };

/// One option per visibility; the current one is ticked.
class VisibilityOptions extends StatelessWidget {
  const VisibilityOptions({super.key, required this.value, required this.onChanged});
  final PhotoVisibility value;
  final ValueChanged<PhotoVisibility> onChanged;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final v in PhotoVisibility.values)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(visibilityIcon(v), color: AppColors.nileNavy),
              title: Text(visibilityLabel(context, v)),
              subtitle: Text(_hint(context, v)),
              trailing: v == value ? const Icon(Icons.check_circle, color: AppColors.lapisBlue) : null,
              selected: v == value,
              onTap: () => onChanged(v),
            ),
        ],
      );
}

/// "Who can see this photo?" Returns the choice, or null if dismissed.
Future<PhotoVisibility?> showVisibilitySheet(BuildContext context, PhotoVisibility current) =>
    showModalBottomSheet<PhotoVisibility>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PosterTitle(ctx.l10n.album_whoCanSee, size: 24),
              VisibilityOptions(value: current, onChanged: (v) => Navigator.pop(ctx, v)),
            ],
          ),
        ),
      ),
    );
