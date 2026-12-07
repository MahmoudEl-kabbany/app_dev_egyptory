import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';

/// First screen for signed-out users (Welcome.png): the Giza dusk scene, the
/// logo, the tagline and the two entry buttons. No logic of its own: the
/// buttons only carry any `?from=` deep link on to sign-up / sign-in.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  String _go(BuildContext context, String target) {
    final from = GoRouterState.of(context).uri.queryParameters['from'];
    return from == null ? target : Uri(path: target, queryParameters: {'from': from}).toString();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PosterSheetPage(
      art: PosterArtStyle.pyramidsDusk,
      artHeight: 520,
      sheetTop: 430,
      scrim: true,
      overlay: const LogoWordmark(fontSize: 28, markSize: 38, onDark: true),
      children: [
        PosterTitle(l10n.ui_welcome_title, size: 56),
        const SizedBox(height: 12),
        Text(
          l10n.ui_welcome_subtitle,
          style: AppTextStyles.body(context.lang, size: 14, weight: FontWeight.w600, color: AppColors.inkMuted, height: 1.45),
        ),
        const SizedBox(height: 20),
        AppButton(l10n.ui_welcome_createAccount, onPressed: () => context.go(_go(context, AppRoutes.signUp))),
        const SizedBox(height: 12),
        AppButton(
          l10n.auth_signIn,
          variant: AppButtonVariant.outline,
          onPressed: () => context.go(_go(context, AppRoutes.signIn)),
        ),
        const SizedBox(height: AppSpacing.md + 2),
        Center(child: Text(l10n.ui_welcome_tagline, style: AppTextStyles.label(context.lang, size: 10).copyWith(letterSpacing: 2.6))),
      ],
    );
  }
}
