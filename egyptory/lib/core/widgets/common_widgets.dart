import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// `context.l10n.explore_title` shortcut.
extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get lang => Localizations.localeOf(this).languageCode;
}

/// Big uppercase poster title, e.g. "WHERE IN EGYPT NEXT?" (Fig. 1).
class PosterTitle extends StatelessWidget {
  const PosterTitle(this.text, {super.key, this.size = 34, this.color});
  final String text;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), style: AppTextStyles.poster(context, size: size, color: color));
}

/// Illustrated poster header used on city / place / plan screens (Fig. 2, 4, 10).
/// Pass [image] when the illustration exists; until then it draws the
/// sun-and-columns fallback in brand colours.
class PosterHeader extends StatelessWidget {
  const PosterHeader({super.key, required this.title, this.subtitle, this.image, this.height = 220, this.trailing});

  final String title;
  final String? subtitle;
  final ImageProvider? image;
  final double height;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (image != null)
            Image(image: image!, fit: BoxFit.cover)
          else
            const ColoredBox(color: AppColors.lapisBlue, child: CustomPaint(painter: _PosterPainter())),
          Positioned(
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom: AppSpacing.md,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                PosterTitle(title, size: 56, color: AppColors.white),
                if (subtitle != null)
                  Text(subtitle!, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          if (trailing != null) Positioned(top: AppSpacing.md, right: AppSpacing.md, child: trailing!),
        ],
      ),
    );
  }
}

class _PosterPainter extends CustomPainter {
  const _PosterPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sun = Paint()..color = AppColors.sunGold;
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.15), size.height * 0.35, sun);
    final col = Paint()..color = AppColors.sunGold.withValues(alpha: 0.9);
    final w = size.width / 11;
    for (var i = 0; i < 5; i++) {
      final x = w * (1 + i * 2);
      canvas.drawRect(Rect.fromLTWH(x, size.height * 0.35, w * 0.8, size.height * 0.65), col);
    }
    canvas.drawRect(Rect.fromLTWH(0, size.height * 0.3, size.width, size.height * 0.07), col);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action});
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
            ?action,
          ],
        ),
      );
}

/// Taste / filter chip (Fig. 2 "Everyone's tastes", Fig. 10 nationality filter).
class TagChip extends StatelessWidget {
  const TagChip({super.key, required this.label, this.selected = false, this.onTap});
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => FilterChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: onTap == null ? null : (_) => onTap!(),
      );
}

/// Small pill badge.
class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, this.background = AppColors.sunGold, this.foreground = AppColors.nileNavy, this.icon});
  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadius.chip)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 14, color: foreground), const SizedBox(width: 4)],
            Text(label, style: TextStyle(color: foreground, fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

/// "Featured" label: MUST be shown on every featured place (proposal 2D).
class FeaturedBadge extends StatelessWidget {
  const FeaturedBadge({super.key});
  @override
  Widget build(BuildContext context) => Pill(context.l10n.common_featured, icon: Icons.star_rounded);
}

/// "Local" badge for tips/reviewers whose home city matches.
class LocalBadge extends StatelessWidget {
  const LocalBadge({super.key});
  @override
  Widget build(BuildContext context) =>
      Pill(context.l10n.common_local, background: AppColors.nileNavy, foreground: AppColors.sunGold);
}

class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.size = 18, this.onChanged});
  final double rating;
  final double size;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            GestureDetector(
              onTap: onChanged == null ? null : () => onChanged!(i),
              child: Icon(
                rating >= i ? Icons.star_rounded : (rating >= i - 0.5 ? Icons.star_half_rounded : Icons.star_outline_rounded),
                size: size,
                color: AppColors.sunGold,
              ),
            ),
        ],
      );
}

/// Overlapping member initials (Fig. 3 header "R S O").
class AvatarStack extends StatelessWidget {
  const AvatarStack({super.key, required this.names, this.size = 28, this.max = 4});
  final List<String> names;
  final double size;
  final int max;

  static const _colors = [AppColors.nileNavy, AppColors.lapisBlue, AppColors.sunGold];

  @override
  Widget build(BuildContext context) {
    final shown = names.take(max).toList();
    final extra = names.length - shown.length;
    final items = [...shown.map((n) => n.isEmpty ? '?' : n.characters.first.toUpperCase()), if (extra > 0) '+$extra'];
    return SizedBox(
      height: size,
      width: size + (items.length - 1) * size * 0.65,
      child: Stack(
        children: [
          for (var i = 0; i < items.length; i++)
            PositionedDirectional(
              start: i * size * 0.65,
              child: CircleAvatar(
                radius: size / 2,
                backgroundColor: AppColors.white,
                child: CircleAvatar(
                  radius: size / 2 - 2,
                  backgroundColor: _colors[i % _colors.length],
                  child: Text(items[i],
                      style: TextStyle(
                        fontSize: size * 0.4,
                        fontWeight: FontWeight.w700,
                        color: _colors[i % _colors.length] == AppColors.sunGold ? AppColors.nileNavy : AppColors.white,
                      )),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator());
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, this.error, this.onRetry});
  final Object? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.danger),
              const SizedBox(height: AppSpacing.sm),
              Text(context.l10n.common_error, style: Theme.of(context).textTheme.titleMedium),
              if (error != null)
                Text('$error', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
              if (onRetry != null) ...[
                const SizedBox(height: AppSpacing.md),
                OutlinedButton(onPressed: onRetry, child: Text(context.l10n.common_retry)),
              ],
            ],
          ),
        ),
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, this.message, this.icon = Icons.explore_outlined, this.action});
  final String? message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 56, color: AppColors.lapisBlue),
              const SizedBox(height: AppSpacing.sm),
              Text(message ?? context.l10n.common_empty, textAlign: TextAlign.center),
              if (action != null) ...[const SizedBox(height: AppSpacing.md), action!],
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
