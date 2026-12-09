import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';

/// The app's confirm dialog (same look as the rest of the kit): an icon badge,
/// a poster title, one or two lines of explanation, then Cancel and the action
/// as two equal buttons. Returns true only when the action is tapped.
///
/// [destructive] (remove, delete, leave) draws the badge in red and the action
/// in navy, so it never looks like the screen's gold primary action.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  IconData icon = Icons.help_outline_rounded,
  bool destructive = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.hero)),
        backgroundColor: AppColors.white,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(
              child: CircleAvatar(
                radius: 30,
                backgroundColor: destructive ? const Color(0xFFFDECEC) : AppColors.skyTint,
                child: Icon(icon, size: 30, color: destructive ? AppColors.danger : AppColors.lapisBlue),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            PosterTitle(title, size: 30, maxLines: 2, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted, height: 1.4),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(children: [
              Expanded(
                child: AppButton(
                  ctx.l10n.common_cancel,
                  variant: AppButtonVariant.outline,
                  size: AppButtonSize.medium,
                  onPressed: () => Navigator.pop(ctx, false),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  confirmLabel,
                  variant: destructive ? AppButtonVariant.navy : AppButtonVariant.primary,
                  size: AppButtonSize.medium,
                  onPressed: () => Navigator.pop(ctx, true),
                ),
              ),
            ]),
          ]),
        ),
      ),
    ) ??
    false;
