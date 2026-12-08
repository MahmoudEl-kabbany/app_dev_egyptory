import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../errors/friendly_error.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'buttons.dart';
import 'l10n_x.dart';
import 'poster_widgets.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(
        child: SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(strokeWidth: 3.5, strokeCap: StrokeCap.round),
        ),
      );
}

/// Round sky-tint badge with an icon, the shared top of error and empty states.
class _StateBadge extends StatelessWidget {
  const _StateBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 80,
        height: 80,
        decoration: const BoxDecoration(color: AppColors.skyTint, shape: BoxShape.circle),
        child: Icon(icon, size: 36, color: color),
      );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, this.error, this.onRetry});

  final Object? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    // Friendly, translated message (core/errors/friendly_error.dart); the raw
    // error is only shown in debug builds. Scrolls instead of overflowing.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StateBadge(icon: errorIcon(error), color: AppColors.danger),
            const SizedBox(height: 16),
            PosterTitle(context.l10n.common_error, size: 28, textAlign: TextAlign.center, maxLines: 2),
            const SizedBox(height: 6),
            Text(
              errorMessage(context.l10n, error),
              textAlign: TextAlign.center,
              style: AppTextStyles.body(lang, size: 14, color: AppColors.inkMuted, height: 1.4),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              AppButton(
                context.l10n.common_retry,
                onPressed: onRetry,
                variant: AppButtonVariant.outline,
                size: AppButtonSize.medium,
                expand: false,
              ),
            ],
            // Raw details for us, collapsed; travelers never see them.
            if (kDebugMode && error != null) ...[
              const SizedBox(height: 12),
              ExpansionTile(
                dense: true,
                title: Text(
                  context.l10n.common_errorDetails,
                  style: AppTextStyles.body(lang, size: 12, color: AppColors.inkMuted),
                ),
                children: [
                  SelectableText(
                    '$error',
                    style: AppTextStyles.body(lang, size: 11, color: AppColors.inkMuted, height: 1.4),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, this.message, this.icon = Icons.explore_outlined, this.action});

  final String? message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StateBadge(icon: icon, color: AppColors.lapisBlue),
              const SizedBox(height: 16),
              Text(
                message ?? context.l10n.common_empty,
                textAlign: TextAlign.center,
                style: AppTextStyles.body(context.lang, size: 14, weight: FontWeight.w600, color: AppColors.inkMuted, height: 1.4),
              ),
              if (action != null) ...[const SizedBox(height: 16), action!],
            ],
          ),
        ),
      );
}

/// Builds a widget from an AsyncSnapshot with standard loading/error views.
/// Handy with StreamBuilder/FutureBuilder.
Widget asyncView<T>(AsyncSnapshot<T> snap, Widget Function(T data) builder) {
  if (snap.hasError) return ErrorView(error: snap.error);
  if (!snap.hasData) return const LoadingView();
  return builder(snap.data as T);
}
