import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/city_themes.dart';
import '../data/egypt_paths.dart';
import '../data/places_repository.dart';
import '../data/poster_looks.dart';
import '../widgets/hub_place_card.dart';
import '../widgets/theme_circle.dart';

/// "Explore today" is not built yet (the route is a placeholder): the hub's
/// button shows "Coming soon" instead. Flip this to true when it is.
const bool exploreTodayReady = false;

/// Height of the hero art in the wireframe (CityHub.png), below the status bar.
const double _heroHeight = 362;

/// How far the white card slides up over the hero.
const double _cardOverlap = 30;

/// Where the hero title starts, below the status bar.
const double _titleTop = 52;

/// The title's glyphs end about this far below [_titleTop] (Bebas 150 at
/// height 0.9). The navy fade behind the title reaches a little past it.
const double _titleGlyphHeight = 124;

/// What the hub shows: the city document (may be missing) and its places.
class _HubData {
  const _HubData(this.city, this.places);

  final City? city;
  final List<Place> places;
}

/// OWNER: Rana Ali. City hub (CityHub.png), `/explore/city/:cityId`.
///
/// Hero poster with the big city name, a white card with the Arabic name and
/// the number of places, theme filters built from the city's own places, three
/// shortcuts (Plan trip, Snap, Explore today), the list of places and the gold
/// "Start a trip" button. A city without places shows an empty state with only
/// the back button.
class CityHubScreen extends StatefulWidget {
  const CityHubScreen({super.key, required this.cityId, this.now});

  final String cityId;

  /// The clock for "Open now" (tests pass a fixed time).
  final DateTime Function()? now;

  @override
  State<CityHubScreen> createState() => _CityHubScreenState();
}

class _CityHubScreenState extends State<CityHubScreen> {
  late Future<_HubData> _data;
  CityTheme? _theme;
  CityTheme? _chip;

  @override
  void initState() {
    super.initState();
    _data = _load();
  }

  Future<_HubData> _load() async {
    final repo = context.read<PlacesRepository>();
    final results = await Future.wait<Object?>([repo.getCity(widget.cityId), repo.getPlacesInCity(widget.cityId)]);
    return _HubData(results[0] as City?, results[1]! as List<Place>);
  }

  void _retry() {
    setState(() {
      _data = _load();
    });
  }

  void _back() => context.canPop() ? context.pop() : context.go(AppRoutes.explore);

  void _planTrip() => context.push(AppRoutes.newTrip(cityId: widget.cityId));

  void _snap() => context.push(AppRoutes.snap);

  void _today() {
    if (exploreTodayReady) {
      context.push(AppRoutes.exploreToday);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.common_comingSoon)));
    }
  }

  /// The city's names: its document, else the governorate list, else the id.
  (String, String) _names(City? city) {
    if (city != null) return (city.nameEn, city.nameAr);
    final g = egyptGovernorates.where((g) => g.cityId == widget.cityId).firstOrNull;
    if (g != null) return (g.nameEn, g.nameAr);
    final id = widget.cityId;
    return (id.isEmpty ? id : id[0].toUpperCase() + id.substring(1), '');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_HubData>(
      future: _data,
      builder: (context, snap) {
        if (snap.hasError) return _Plain(onBack: _back, child: ErrorView(error: snap.error, onRetry: _retry));
        if (!snap.hasData) return _Plain(onBack: _back, child: const LoadingView());
        final data = snap.data!;
        final (name, nameAr) = _names(data.city);
        if (data.places.isEmpty) {
          return _Plain(
            onBack: _back,
            child: EmptyState(message: context.l10n.explore_hubEmpty(name), icon: Icons.explore_outlined),
          );
        }
        return _content(context, data, name, nameAr);
      },
    );
  }

  Widget _content(BuildContext context, _HubData data, String name, String nameAr) {
    final l10n = context.l10n;
    final themes = themesFor(data.places);
    // A filter chosen earlier that this city no longer has (after a retry) is dropped.
    final selected = themes.contains(_theme) ? _theme : null;
    // Chips are offered only when they have a place inside the selected circle.
    final chips = chipThemesWithin(data.places, selected);
    final chip = chips.contains(_chip) ? _chip : null;
    final shown = orderForHub(filterForHub(data.places, circle: selected, chip: chip));
    final now = (widget.now ?? DateTime.now)();
    final inset = MediaQuery.paddingOf(context).top;
    final heroHeight = _heroHeight + inset;
    // The navy fade is solid behind the title and gone a little below it.
    final titleEnd = ((inset + _titleTop + _titleGlyphHeight) / heroHeight).clamp(0.0, 0.8);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The hero is drawn `_cardOverlap` taller than its slot: the white card below paints over the extra.
            SizedBox(
              height: heroHeight - _cardOverlap,
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minHeight: heroHeight,
                maxHeight: heroHeight,
                child: SizedBox(
                  height: heroHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      KeyedSubtree(key: const ValueKey('hubHeroArt'), child: posterLookFor(widget.cityId).scene()),
                      // Keeps the gold title readable on any poster (the Luxor poster has a gold sun up there).
                      DecoratedBox(
                        key: const ValueKey('hubHeroScrim'),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0, titleEnd * 0.75, titleEnd + 0.15],
                            colors: [
                              AppColors.nileNavy.withValues(alpha: 0.9),
                              AppColors.nileNavy.withValues(alpha: 0.75),
                              AppColors.nileNavy.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        start: 18,
                        end: 18,
                        top: inset + _titleTop,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            AppTextStyles.upper('en', name),
                            maxLines: 1,
                            style: AppTextStyles.headline('en', size: 150, color: AppColors.sunGold, letterSpacing: 3).copyWith(height: 0.9),
                          ),
                        ),
                      ),
                      PositionedDirectional(top: inset + 16, start: 16, child: BackCircleButton(onPressed: _back)),
                    ],
                  ),
                ),
              ),
            ),
            DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.hero)),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.screen, 18, AppSpacing.screen, AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: nameAr.isEmpty
                              ? const SizedBox.shrink()
                              : Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  // 38px Reem Kufi: `display` draws at 0.8 of the size it is given.
                                  child: ArabicText(nameAr, display: true, size: 38 / 0.8, maxLines: 1, height: 1.0),
                                ),
                        ),
                        const SizedBox(width: 8),
                        Pill(
                          l10n.explore_hubPlaceCount(data.places.length),
                          background: AppColors.skyTint,
                          foreground: AppColors.lapisBlue,
                        ),
                      ],
                    ),
                    if (themes.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      _ThemeRow(
                        cityId: widget.cityId,
                        themes: themes,
                        selected: selected,
                        onChanged: (t) => setState(() {
                          final next = tapCircle(data.places, circle: t, chip: chip);
                          _theme = next.circle;
                          _chip = next.chip;
                        }),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CircleShortcut(icon: Icons.border_all_outlined, label: l10n.explore_hubPlanTrip, onTap: _planTrip),
                        CircleShortcut(icon: Icons.photo_camera_outlined, label: l10n.explore_hubSnap, onTap: _snap),
                        CircleShortcut(icon: Icons.today_outlined, label: l10n.explore_hubToday, onTap: _today),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SectionTitle(l10n.explore_hubPlacesIn(name)),
                    if (chips.isNotEmpty) ...[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final c in chips)
                            _FilterChip(
                              label: c == CityTheme.food ? l10n.explore_themeFood : l10n.explore_themeHiddenGems,
                              selected: c == chip,
                              onTap: () => setState(() => _chip = c == chip ? null : c),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    if (shown.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Text(
                          l10n.explore_hubNoMatch,
                          style: AppTextStyles.body(context.lang, size: 13, weight: FontWeight.w600, color: AppColors.inkMuted),
                        ),
                      ),
                    for (final p in shown) ...[
                      HubPlaceCard(
                        key: ValueKey(p.id),
                        place: p,
                        status: openStatus(p, now),
                        onTap: () => context.push(AppRoutes.place(p.id)),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    const SizedBox(height: 4),
                    AppButton(l10n.explore_hubStartTrip(name), onPressed: _planTrip),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The four theme circles spread like the wireframe's row (76px each, equal
/// gaps), the same in every city. A circle the city has no place for is faded
/// and not tappable; tapping the selected one clears the filter.
class _ThemeRow extends StatelessWidget {
  const _ThemeRow({required this.cityId, required this.themes, required this.selected, required this.onChanged});

  final String cityId;
  final List<CityTheme> themes;
  final CityTheme? selected;
  final ValueChanged<CityTheme?> onChanged;

  String _label(CityTheme t, BuildContext context) {
    final l10n = context.l10n;
    return switch (t) {
      CityTheme.islamic => l10n.explore_themeIslamic,
      CityTheme.coptic => l10n.explore_themeCoptic,
      CityTheme.pharaonic => l10n.explore_themePharaonic,
      CityTheme.nile => l10n.explore_themeNile,
      CityTheme.hiddenGems => l10n.explore_themeHiddenGems,
      CityTheme.food => l10n.explore_themeFood,
    };
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          // The wireframe spreads four 76px circles across the width.
          final gap = ((box.maxWidth - maxCityThemes * 76) / (maxCityThemes - 1)).clamp(0.0, 40.0);
          return Row(
            children: [
              for (var i = 0; i < circleThemes.length; i++) ...[
                if (i > 0) SizedBox(width: gap),
                ThemeCircle(
                  art: artForTheme(circleThemes[i], cityId),
                  label: _label(circleThemes[i], context),
                  selected: circleThemes[i] == selected,
                  enabled: themes.contains(circleThemes[i]),
                  onTap: () => onChanged(circleThemes[i] == selected ? null : circleThemes[i]),
                ),
              ],
            ],
          );
        },
      );
}

/// A Hidden gems / Food filter: a pill chip, gold-outlined while on. Tapping
/// the one that is on clears it.
class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = StadiumBorder(side: BorderSide(color: selected ? AppColors.sunGold : AppColors.skyTint, width: 2));
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.goldTint : AppColors.skyTint,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: Text(
              label,
              style: AppTextStyles.body(context.lang, size: 12, weight: FontWeight.w800, color: AppColors.nileNavy),
            ),
          ),
        ),
      ),
    );
  }
}

/// Loading, error and empty states: centred content with only the back button.
class _Plain extends StatelessWidget {
  const _Plain({required this.onBack, required this.child});

  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(child: child),
              PositionedDirectional(
                top: 16,
                start: 16,
                // The plain page is white, so the back circle is tinted (white would vanish).
                child: CircleIconButton(
                  icon: Icons.chevron_left_rounded,
                  iconSize: 26,
                  background: AppColors.skyTint,
                  semanticLabel: context.l10n.common_back,
                  onPressed: onBack,
                ),
              ),
            ],
          ),
        ),
      );
}
