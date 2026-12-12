import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/widgets/place_photo.dart';
import '../../trips/logic/taste_catalog.dart';

/// Tastes needed before the AI can rank plans well.
const int minTastes = 3;

/// The place photo that shows each taste best (assets/images, credits in
/// CREDITS.md). Every taste in [TasteCatalog] has one.
const Map<String, String> tastePhotoPlace = {
  'ancient-history': 'giza-pyramids',
  'islamic-history': 'cairo-al-azhar',
  'coptic-history': 'cairo-hanging-church',
  'fatimid': 'cairo-muizz-street',
  'temples': 'luxor-karnak',
  'museums': 'cairo-egyptian-museum',
  'street-food': 'cairo-abou-tarek',
  'hidden-gems': 'giza-dahshur-pyramids',
  'bazaars': 'luxor-souk',
  'sunsets': 'luxor-felucca',
  'nile': 'luxor-corniche',
  'photography': 'luxor-hatshepsut-temple',
  'architecture': 'cairo-citadel',
  'night': 'cairo-khan-el-khalili',
  'slow-pace': 'cairo-beit-el-suhaymi',
};

/// Opens the "What do you love?" sheet. Returns the picked taste ids, or null
/// when the traveler closes it ("Not now", drag down, back).
Future<List<String>?> showTasteSheet(BuildContext context, {required String cityName, Set<String> initial = const {}}) =>
    showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      useSafeArea: true,
      builder: (_) => TasteSheet(cityName: cityName, initial: initial),
    );

/// OWNER: Rana Ali. The taste picker before AI matching: a poster header,
/// postcard photo tiles in a 3-column grid, and a gold "Show my matches"
/// that unlocks at [minTastes].
class TasteSheet extends StatefulWidget {
  const TasteSheet({super.key, required this.cityName, this.initial = const {}});

  final String cityName;
  final Set<String> initial;

  @override
  State<TasteSheet> createState() => _TasteSheetState();
}

class _TasteSheetState extends State<TasteSheet> {
  late final Set<String> _picked = {...widget.initial};

  void _toggle(String id) => setState(() => _picked.contains(id) ? _picked.remove(id) : _picked.add(id));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.lang;
    final left = minTastes - _picked.length;
    return FractionallySizedBox(
      heightFactor: 0.92,
      child: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _header(context)),
                SliverPadding(
                  padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.lg),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: AppSpacing.sm + 2,
                      crossAxisSpacing: AppSpacing.sm + 2,
                      childAspectRatio: 0.78,
                    ),
                    delegate: SliverChildBuilderDelegate(childCount: TasteCatalog.all.length, (context, i) {
                      final t = TasteCatalog.all[i];
                      return TasteTile(
                        key: ValueKey('taste_${t.id}'),
                        label: t.label,
                        placeId: tastePhotoPlace[t.id],
                        selected: _picked.contains(t.id),
                        onTap: () => _toggle(t.id),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.screen, AppSpacing.md - 4, AppSpacing.screen, AppSpacing.sm),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Progress(count: _picked.length),
                  const SizedBox(height: AppSpacing.sm + 4),
                  AppButton(
                    left > 0 ? l10n.matching_tastePickMore(left) : l10n.matching_tasteShow,
                    key: const ValueKey('tasteShow'),
                    icon: left > 0 ? null : Icons.auto_awesome,
                    onPressed: left > 0
                        ? null
                        : () => Navigator.pop(context, [
                            for (final t in TasteCatalog.all)
                              if (_picked.contains(t.id)) t.id,
                          ]),
                  ),
                  TextButton(
                    key: const ValueKey('tasteNotNow'),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      l10n.matching_tasteNotNow,
                      style: AppTextStyles.body(lang, weight: FontWeight.w700, color: AppColors.inkMuted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Poster header: lapis band with a gold sun, the kicker pill, the Bebas
  /// title and the line that says what happens next.
  Widget _header(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.lang;
    return ClipRRect(
      borderRadius: const BorderRadiusDirectional.vertical(top: Radius.circular(AppRadius.sheet)),
      child: DecoratedBox(
        decoration: const BoxDecoration(color: AppColors.nileNavy),
        child: Stack(
          children: [
            const PositionedDirectional(end: -52, top: -62, child: _Sun(size: 150)),
            // Drag handle, light on the navy poster.
            PositionedDirectional(
              start: 0,
              end: 0,
              top: 10,
              child: Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(color: AppColors.white.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(AppRadius.chip)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, AppSpacing.lg - 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Pill(l10n.matching_tasteKicker.toUpperCase(), icon: Icons.auto_awesome, dense: true),
                  const SizedBox(height: AppSpacing.sm + 4),
                  Text(l10n.matching_tasteTitle.toUpperCase(), style: AppTextStyles.poster(context, size: 44, color: AppColors.white)),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.matching_tasteSubtitle(widget.cityName),
                    style: AppTextStyles.body(lang, size: 14, color: AppColors.white.withValues(alpha: 0.82), height: 1.45),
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

/// A postcard: the taste's place photo, a navy fade, the label in white.
/// Picked: a gold frame, a gold check and a slight lift.
class TasteTile extends StatelessWidget {
  const TasteTile({super.key, required this.label, required this.placeId, required this.selected, required this.onTap});

  final String label;
  final String? placeId;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final asset = placeId == null ? null : placePhotoAsset(placeId!, card: true);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 0.96 : 1,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: selected ? AppColors.sunGold : AppColors.white,
              borderRadius: BorderRadius.circular(AppRadius.card),
              boxShadow: [
                BoxShadow(
                  color: AppColors.nileNavy.withValues(alpha: selected ? 0.22 : 0.10),
                  blurRadius: selected ? 14 : 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card - 3),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (asset != null)
                    Image.asset(asset, fit: BoxFit.cover, cacheWidth: 360, excludeFromSemantics: true)
                  else
                    const ColoredBox(color: AppColors.midNavy),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.35, 1],
                        colors: [
                          AppColors.nileNavy.withValues(alpha: 0),
                          AppColors.nileNavy.withValues(alpha: selected ? 0.92 : 0.82),
                        ],
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 10,
                    end: 8,
                    bottom: 9,
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body(lang, size: 13, weight: FontWeight.w800, color: AppColors.white, height: 1.15),
                    ),
                  ),
                  PositionedDirectional(
                    top: 7,
                    end: 7,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 160),
                      transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                      child: selected
                          ? Container(
                              key: const ValueKey('on'),
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(color: AppColors.sunGold, shape: BoxShape.circle),
                              child: const Icon(Icons.check_rounded, size: 17, color: AppColors.nileNavy),
                            )
                          : Container(
                              key: const ValueKey('off'),
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.white.withValues(alpha: 0.85), width: 2),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "2 picked" with three gold segments that fill up to [minTastes].
class _Progress extends StatelessWidget {
  const _Progress({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return Row(
      children: [
        for (var i = 0; i < minTastes; i++) ...[
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 5,
              decoration: BoxDecoration(
                color: i < count ? AppColors.sunGold : AppColors.skyTint,
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs + 2),
        ],
        const SizedBox(width: AppSpacing.xs),
        Text(
          context.l10n.matching_tasteCount(count),
          style: AppTextStyles.label(lang, color: count >= minTastes ? AppColors.deepGold : AppColors.inkMuted),
        ),
      ],
    );
  }
}

/// A flat pale-gold sun for the header.
class _Sun extends StatelessWidget {
  const _Sun({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(color: AppColors.goldLight, shape: BoxShape.circle),
  );
}
