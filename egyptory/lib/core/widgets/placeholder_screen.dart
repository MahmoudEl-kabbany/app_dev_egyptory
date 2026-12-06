import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'common_widgets.dart';

/// Stand-in for a screen that hasn't been built yet. Every route in the app
/// points to a real screen or to one of these, so the whole navigation works
/// from day one.
///
/// To build the real screen: create it in your feature's `screens/` folder
/// and change the `builder:` in your `<feature>_routes.dart`. Nothing else
/// changes.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.owner,
    this.figure,
    this.description,
    this.params = const {},
    this.links = const {},
    this.showAppBar = true,
  });

  final String title;

  /// Teammate who owns this screen.
  final String owner;

  /// Wireframe figure in the proposal, e.g. "Fig. 3".
  final String? figure;
  final String? description;

  /// Route params, shown so you can confirm the right IDs arrive.
  final Map<String, String?> params;

  /// Label → location, to navigate to related routes while testing.
  final Map<String, String> links;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final body = ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        PosterTitle(title, size: 40),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            Pill(context.l10n.ui_owner(owner), icon: Icons.person_outline),
            if (figure != null) Pill(figure!, background: AppColors.skyTint, icon: Icons.image_outlined),
            Pill(context.l10n.common_comingSoon, background: AppColors.goldTint),
          ],
        ),
        if (description != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(description!, style: Theme.of(context).textTheme.bodyLarge),
        ],
        if (params.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          SectionTitle(context.l10n.ui_routeParams),
          for (final e in params.entries) Text('${e.key} = ${e.value ?? '(none)'}'),
        ],
        if (links.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          SectionTitle(context.l10n.ui_goTo),
          for (final e in links.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppButton(e.key, onPressed: () => context.push(e.value), variant: AppButtonVariant.outline, size: AppButtonSize.medium),
            ),
        ],
      ],
    );
    if (!showAppBar) return SafeArea(child: body);
    return Scaffold(appBar: AppBar(), body: body);
  }
}
