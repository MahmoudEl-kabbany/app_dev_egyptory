import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'widgets.dart';

/// Developer gallery: every theme token, widget and button state on one
/// scrolling page, so each can be compared with the wireframes. The EN | عربي
/// switch in the app bar flips the whole app to Arabic (RTL) and back.
///
/// Debug builds only: it is registered in `features/dev/dev_routes.dart`.
class WidgetGalleryScreen extends StatefulWidget {
  const WidgetGalleryScreen({super.key});

  @override
  State<WidgetGalleryScreen> createState() => _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends State<WidgetGalleryScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  int _chip = 0;
  int _filter = 1;
  int _tab = 0;
  int _role = 0;
  int _visibility = 1;
  bool _switch = true;
  int _days = 7;
  int _day = 2;
  int _city = 1;
  double _rating = 4;
  bool _deep = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  static const _swatches = <(String, Color)>[
    ('nileNavy', AppColors.nileNavy),
    ('lapisBlue', AppColors.lapisBlue),
    ('sunGold', AppColors.sunGold),
    ('deepGold', AppColors.deepGold),
    ('skyTint', AppColors.skyTint),
    ('goldTint', AppColors.goldTint),
    ('goldLight', AppColors.goldLight),
    ('goldMid', AppColors.goldMid),
    ('midNavy', AppColors.midNavy),
    ('ink', AppColors.ink),
    ('inkMuted', AppColors.inkMuted),
    ('hint', AppColors.hint),
    ('divider', AppColors.divider),
    ('borderStrong', AppColors.borderStrong),
    ('handle', AppColors.handle),
    ('danger', AppColors.danger),
    ('success', AppColors.success),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tastes = [l10n.ui_gallery_taste1, l10n.ui_gallery_taste2, l10n.ui_gallery_taste3];
    final nationalities = [l10n.ui_gallery_all, l10n.ui_gallery_french, l10n.ui_gallery_german];
    final names = [l10n.ui_gallery_nameRana, l10n.ui_gallery_nameSalma, l10n.ui_gallery_nameOmar];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.ui_gallery_title),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.xl),
        children: [
          // ---- Colors ------------------------------------------------------------
          _Section(l10n.ui_gallery_colors, [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final (name, color) in _swatches)
                  SizedBox(
                    width: 96,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.divider),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(name, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11)),
                        Text(
                          '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
                          textDirection: TextDirection.ltr, // codes stay left-to-right in Arabic
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ]),

          // ---- Typography ----------------------------------------------------------
          _Section(l10n.ui_gallery_type, [
            PosterTitle(l10n.ui_gallery_headline, size: 56),
            const SizedBox(height: AppSpacing.sm),
            PosterTitle(l10n.ui_gallery_headline, size: 46),
            const SizedBox(height: AppSpacing.sm),
            PosterTitle(l10n.ui_gallery_headline, size: 36),
            const SizedBox(height: AppSpacing.sm),
            PosterTitle(l10n.ui_gallery_headline, size: 28),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.ui_gallery_subtitle, style: Theme.of(context).textTheme.titleLarge),
            Text(l10n.ui_gallery_body, style: Theme.of(context).textTheme.bodyLarge),
            Text(l10n.ui_gallery_body, style: Theme.of(context).textTheme.bodyMedium),
            Text(l10n.ui_gallery_body, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: AppSpacing.sm),
            Text(AppTextStyles.upper(context.lang, l10n.auth_email), style: AppTextStyles.label(context.lang)),
          ]),

          // ---- Buttons ----------------------------------------------------------
          _Section(l10n.ui_gallery_buttons, [
            AppButton(l10n.ui_gallery_primary, onPressed: () {}),
            const _Gap(),
            AppButton(l10n.ui_gallery_primary, onPressed: () {}, icon: Icons.auto_awesome),
            const _Gap(),
            AppButton(l10n.ui_gallery_disabled, onPressed: null),
            const _Gap(),
            AppButton(l10n.common_loading, onPressed: () {}, loading: true),
            const _Gap(),
            AppButton(l10n.ui_gallery_lockPlan, onPressed: () {}, variant: AppButtonVariant.navy),
            const _Gap(),
            AppButton(l10n.auth_signIn, onPressed: () {}, variant: AppButtonVariant.outline),
            const _Gap(),
            AppButton(l10n.ui_gallery_disabled, onPressed: null, variant: AppButtonVariant.outline),
            const _Gap(),
            Row(children: [
              Expanded(child: AppButton(l10n.ui_gallery_requestJoin, onPressed: () {}, size: AppButtonSize.medium)),
              const SizedBox(width: AppSpacing.sm),
              AppButton(l10n.ui_gallery_viewPlan, onPressed: () {}, variant: AppButtonVariant.outline, size: AppButtonSize.medium, expand: false),
            ]),
            const _Gap(),
            Row(children: [
              Expanded(
                child: AppButton(l10n.ui_gallery_accept, onPressed: () {}, variant: AppButtonVariant.navy, size: AppButtonSize.medium, icon: Icons.check_rounded),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(l10n.ui_gallery_reject, onPressed: () {}, variant: AppButtonVariant.outline, size: AppButtonSize.medium, icon: Icons.close_rounded),
              ),
            ]),
            const _Gap(),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(color: AppColors.nileNavy, borderRadius: BorderRadius.circular(22)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppButton(l10n.ui_gallery_boost, onPressed: () {}, size: AppButtonSize.compact, expand: false),
                  const SizedBox(width: AppSpacing.sm),
                  AppButton(l10n.ui_gallery_veto, onPressed: () {}, variant: AppButtonVariant.white, size: AppButtonSize.compact, expand: false),
                ],
              ),
            ),
            const _Gap(),
            Row(children: [
              Expanded(child: FilledButton(onPressed: () {}, child: Text(l10n.common_save))),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: OutlinedButton(onPressed: () {}, child: Text(l10n.common_cancel))),
            ]),
            const _Gap(),
            Row(children: [
              TextButton(onPressed: () {}, child: Text(l10n.ui_gallery_edit)),
              const Spacer(),
              CircleIconButton(icon: Icons.close_rounded, onPressed: () {}, background: AppColors.skyTint, semanticLabel: l10n.common_cancel),
              const SizedBox(width: AppSpacing.sm),
              const BackCircleButton(),
            ]),
          ]),

          // ---- Chips and badges ---------------------------------------------------
          _Section(l10n.ui_gallery_chips, [
            Wrap(spacing: AppSpacing.chipGap, runSpacing: AppSpacing.chipGap, children: [
              for (var i = 0; i < tastes.length; i++)
                TagChip(label: tastes[i], selected: _chip == i, onTap: () => setState(() => _chip = i)),
            ]),
            const SizedBox(height: AppSpacing.sm),
            Wrap(spacing: AppSpacing.chipGap, runSpacing: AppSpacing.chipGap, children: [
              for (var i = 0; i < nationalities.length; i++)
                TagChip(label: nationalities[i], selected: _filter == i, tone: TagChipTone.navy, onTap: () => setState(() => _filter = i)),
              TagChip(label: l10n.ui_gallery_taste1, dense: true),
            ]),
            const SizedBox(height: AppSpacing.md),
            Wrap(spacing: AppSpacing.chipGap, runSpacing: AppSpacing.chipGap, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Pill(l10n.ui_gallery_posterBadge),
              Pill(l10n.ui_gallery_stepOf, background: AppColors.skyTint, foreground: AppColors.lapisBlue),
              Pill(l10n.ui_gallery_live, background: AppColors.lapisBlue, foreground: AppColors.white, dense: true),
              Pill(l10n.ui_gallery_posterBadge, background: AppColors.white, foreground: AppColors.nileNavy, dense: true),
              const FeaturedBadge(),
              LocalBadge(city: l10n.ui_gallery_luxor),
              const LocalBadge(),
              const MatchBadge(percent: 92),
              const MatchBadge(percent: 71, style: MatchBadgeStyle.soft),
              const MatchBadge(percent: 88, style: MatchBadgeStyle.circle),
              const MatchBadge(percent: 82, style: MatchBadgeStyle.circle, size: 52),
            ]),
          ]),

          // ---- Avatars, ratings, progress --------------------------------------------
          _Section(l10n.ui_gallery_avatars, [
            Row(children: [
              InitialsAvatar(names[0], tone: AvatarTone.navy),
              const SizedBox(width: AppSpacing.sm),
              InitialsAvatar(names[1], tone: AvatarTone.lapis, size: 34),
              const SizedBox(width: AppSpacing.sm),
              InitialsAvatar(names[2], tone: AvatarTone.gold, size: 40),
              const SizedBox(width: AppSpacing.sm),
              InitialsAvatar(names[1], tone: AvatarTone.lapis, size: 56),
              const Spacer(),
              AvatarStack(names: [...names, ...names]),
            ]),
            const SizedBox(height: AppSpacing.md),
            const Row(children: [
              RatingStars(rating: 5, size: 14),
              SizedBox(width: AppSpacing.md),
              RatingStars(rating: 3.5, size: 18),
              SizedBox(width: AppSpacing.md),
              RatingStars(rating: 0, size: 18),
            ]),
            const SizedBox(height: AppSpacing.sm),
            RatingStars(rating: _rating, size: 32, gap: 3, onChanged: (v) => setState(() => _rating = v.toDouble())),
            const SizedBox(height: AppSpacing.md),
            const AppProgressBar(value: 7 / 27),
            const SizedBox(height: AppSpacing.sm),
            const AppProgressBar(value: 0.55, height: 6),
          ]),

          // ---- Inputs ---------------------------------------------------------------
          _Section(l10n.ui_gallery_inputs, [
            LabeledTextField(
              label: l10n.auth_email,
              controller: _email,
              hint: l10n.ui_gallery_emailHint,
              leadingIcon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
            ),
            const _Gap(),
            LabeledTextField(
              label: l10n.auth_password,
              controller: _password,
              hint: l10n.ui_gallery_passwordHint,
              leadingIcon: Icons.lock_outline_rounded,
              obscureText: true,
            ),
            const _Gap(),
            LabeledTextField(
              label: l10n.auth_displayName,
              hint: l10n.ui_gallery_emailHint,
              leadingIcon: Icons.person_outline_rounded,
              errorText: l10n.ui_gallery_errorText,
            ),
            const _Gap(),
            LabeledTextField(label: l10n.auth_displayName, hint: l10n.ui_gallery_emailHint, enabled: false),
          ]),

          // ---- Option cards ---------------------------------------------------------
          _Section(l10n.ui_gallery_options, [
            OptionCard(
              icon: Icons.explore_outlined,
              title: l10n.ui_gallery_roleTraveler,
              subtitle: l10n.ui_gallery_roleTravelerSub,
              selected: _role == 0,
              onTap: () => setState(() => _role = 0),
            ),
            const SizedBox(height: 10),
            OptionCard(
              icon: Icons.storefront_outlined,
              title: l10n.ui_gallery_roleOwner,
              subtitle: l10n.ui_gallery_roleOwnerSub,
              selected: _role == 1,
              onTap: () => setState(() => _role = 1),
            ),
            const SizedBox(height: AppSpacing.md),
            OptionCard(
              size: OptionCardSize.compact,
              icon: Icons.lock_outline_rounded,
              title: l10n.ui_gallery_visOnlyMe,
              subtitle: l10n.ui_gallery_visOnlyMeSub,
              selected: _visibility == 0,
              onTap: () => setState(() => _visibility = 0),
            ),
            const SizedBox(height: AppSpacing.sm),
            OptionCard(
              size: OptionCardSize.compact,
              icon: Icons.groups_outlined,
              title: l10n.ui_gallery_visGroup,
              subtitle: l10n.ui_gallery_visGroupSub,
              selected: _visibility == 1,
              onTap: () => setState(() => _visibility = 1),
            ),
          ]),

          // ---- Cards and callouts --------------------------------------------------
          _Section(l10n.ui_gallery_cards, [
            AppCard(
              radius: 22,
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.ui_gallery_karnak, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(l10n.ui_gallery_tileSubtitle, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                AiCallout(text: l10n.ui_gallery_aiReason, dense: true),
              ]),
            ),
            const _Gap(),
            AppCard(
              tone: AppCardTone.highlight,
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                InitialsAvatar(names[2], size: 34),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text(names[2], style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(width: 6),
                      LocalBadge(city: l10n.ui_gallery_luxor),
                    ]),
                    const SizedBox(height: 4),
                    Text(l10n.ui_gallery_summaryText, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.ink)),
                  ]),
                ),
              ]),
            ),
            const _Gap(),
            AiCallout(title: l10n.ui_gallery_summaryTitle, caption: l10n.ui_gallery_summaryCaption, text: l10n.ui_gallery_summaryText),
            const _Gap(),
            InfoBanner(text: l10n.ui_gallery_bannerText, icon: Icons.lock_outline_rounded, actionLabel: l10n.ui_gallery_edit, onAction: () {}),
            const _Gap(),
            AppCard(
              tone: AppCardTone.soft,
              child: Row(children: [
                const MatchBadge(percent: 82, style: MatchBadgeStyle.circle),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.ui_gallery_aiReason, style: Theme.of(context).textTheme.bodySmall)),
              ]),
            ),
            const _Gap(),
            StatsRow(items: [
              StatItem(value: '6', label: l10n.ui_gallery_statPlans),
              StatItem(value: '4.8', label: l10n.ui_gallery_statRating),
              StatItem(value: '2', label: l10n.ui_gallery_statCities),
            ]),
          ]),

          // ---- Tabs and toggles ------------------------------------------------------
          _Section(l10n.ui_gallery_tabs, [
            UnderlineTabs(
              labels: [l10n.ui_gallery_tabReviews, l10n.ui_gallery_tabTips, l10n.ui_gallery_tabAbout],
              selectedIndex: _tab,
              onChanged: (i) => setState(() => _tab = i),
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, runSpacing: AppSpacing.sm, spacing: AppSpacing.sm, children: [
              SegmentedPill<bool>(
                background: AppColors.skyTint,
                value: _deep,
                onChanged: (v) => setState(() => _deep = v),
                items: [
                  SegmentedItem(value: false, label: l10n.ui_gallery_thirty),
                  SegmentedItem(value: true, label: l10n.ui_gallery_deeper),
                ],
              ),
            ]),
          ]),

          // ---- Posters ---------------------------------------------------------------
          _Section(l10n.ui_gallery_posters, [
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: PosterHeader(
                title: l10n.ui_gallery_karnak,
                titleAr: l10n.ui_gallery_karnakAr,
                height: 178,
                titleSize: 44,
                leading: const BackCircleButton(size: 38),
                bottom: const RatingStars(rating: 4.8, size: 14, gap: 6),
              ),
            ),
            const _Gap(),
            ArabicText(l10n.ui_gallery_narrationAr, size: 15),
            const _Gap(),
            PosterCard(
              height: 168,
              topStart: Pill(l10n.ui_gallery_boostedBy),
              footer: PosterCardFooter(
                title: l10n.ui_gallery_karnak,
                subtitle: l10n.ui_gallery_tileSubtitle,
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  AppButton(l10n.ui_gallery_boost, onPressed: () {}, size: AppButtonSize.compact, expand: false),
                  const SizedBox(width: AppSpacing.sm),
                  AppButton(l10n.ui_gallery_veto, onPressed: () {}, variant: AppButtonVariant.white, size: AppButtonSize.compact, expand: false),
                ]),
              ),
            ),
            const _Gap(),
            PosterCard(
              height: 112,
              art: PosterArtStyle.nile,
              topStart: Row(mainAxisSize: MainAxisSize.min, children: [
                const MatchBadge(percent: 92),
                const SizedBox(width: 6),
                Pill(l10n.ui_gallery_womenOnly, background: AppColors.white, dense: true),
              ]),
              bottomEnd: AvatarStack(names: names),
            ),
            const _Gap(),
            SizedBox(
              height: 196,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  CityPosterCard(name: l10n.ui_gallery_cairo, secondaryName: l10n.ui_gallery_cairoOther, darkText: true),
                  const SizedBox(width: 10),
                  CityPosterCard(name: l10n.ui_gallery_luxor, secondaryName: l10n.ui_gallery_luxorOther, art: PosterArtStyle.temple),
                  const SizedBox(width: 10),
                  CityPosterCard(name: l10n.ui_gallery_aswan, secondaryName: l10n.ui_gallery_aswanOther, art: PosterArtStyle.nile),
                ],
              ),
            ),
          ]),

          // ---- Planner and city pieces ---------------------------------------------------
          _Section(l10n.ui_gallery_more, [
            DaysStepper(days: _days, onChanged: (v) => setState(() => _days = v)),
            const _Gap(),
            DayCircles(count: 5, selected: _day, onChanged: (v) => setState(() => _day = v)),
            const _Gap(),
            const Row(children: [
              PosterThumb(size: 46),
              SizedBox(width: 10),
              PosterThumb(size: 56, art: PosterArtStyle.nile),
              SizedBox(width: 10),
              PosterThumb(size: 136, art: PosterArtStyle.pyramids),
            ]),
            const _Gap(),
            Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              CircleShortcut(icon: Icons.route_rounded, label: l10n.ui_gallery_shortcutPlan, onTap: () {}),
              CircleShortcut(icon: Icons.photo_camera_rounded, label: l10n.ui_gallery_shortcutSnap, onTap: () {}),
              CircleShortcut(icon: Icons.restaurant_rounded, label: l10n.ui_gallery_shortcutFood, onTap: () {}),
            ]),
            const _Gap(),
            Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              CityCircle(name: l10n.ui_gallery_cairo, selected: _city == 0, onTap: () => setState(() => _city = 0)),
              CityCircle(name: l10n.ui_gallery_luxor, art: PosterArtStyle.temple, selected: _city == 1, onTap: () => setState(() => _city = 1)),
              CityCircle(name: l10n.ui_gallery_aswan, art: PosterArtStyle.nile, selected: _city == 2, onTap: () => setState(() => _city = 2)),
            ]),
            const _Gap(),
            PillTextField(hint: l10n.ui_gallery_askHint, actionLabel: l10n.ui_voiceInput, onAction: () {}),
            const _Gap(),
            const Row(children: [
              LogoMark(size: 56),
              SizedBox(width: 16),
              LogoWordmark(),
              SizedBox(width: 16),
            ]),
            const _Gap(),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.nileNavy, borderRadius: BorderRadius.circular(22)),
              child: const LogoWordmark(fontSize: 28, onDark: true),
            ),
          ]),

          // ---- Dialogs, sheets, snackbars -----------------------------------------------
          _Section(l10n.ui_gallery_overlays, [
            Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
              AppButton(l10n.ui_gallery_showDialog, onPressed: _showDialog, variant: AppButtonVariant.outline, size: AppButtonSize.medium, expand: false),
              AppButton(l10n.ui_gallery_showSheet, onPressed: _showSheet, variant: AppButtonVariant.outline, size: AppButtonSize.medium, expand: false),
              AppButton(l10n.ui_gallery_showSnack, onPressed: _showSnack, variant: AppButtonVariant.outline, size: AppButtonSize.medium, expand: false),
            ]),
            const _Gap(),
            Container(
              color: AppColors.skyTint,
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: PosterSheet(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Text(l10n.ui_gallery_sheetTitle, style: Theme.of(context).textTheme.headlineMedium),
                ),
              ),
            ),
          ]),

          // ---- Controls ----------------------------------------------------------------
          _Section(l10n.ui_gallery_controls, [
            AppCard(
              tone: AppCardTone.soft,
              child: Row(children: [
                Expanded(child: Text(l10n.ui_gallery_switchLabel, style: Theme.of(context).textTheme.bodyMedium)),
                Switch(value: _switch, onChanged: (v) => setState(() => _switch = v)),
              ]),
            ),
            const _Gap(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: InitialsAvatar(names[1], tone: AvatarTone.lapis, size: 40),
              title: Text(l10n.ui_gallery_karnak),
              subtitle: Text(l10n.ui_gallery_tileSubtitle),
              trailing: const RatingStars(rating: 5, size: 14),
            ),
            const Divider(),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _switch,
              onChanged: (v) => setState(() => _switch = v ?? false),
              title: Text(l10n.ui_gallery_switchLabel),
            ),
          ]),

          // ---- States ------------------------------------------------------------------
          _Section(l10n.ui_gallery_states, [
            const SizedBox(height: 56, child: LoadingView()),
            SizedBox(height: 230, child: EmptyState(message: l10n.common_empty)),
            SizedBox(height: 320, child: ErrorView(error: l10n.ui_gallery_errorText, onRetry: () {})),
          ]),
        ],
      ),
    );
  }

  void _showDialog() {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.ui_gallery_dialogTitle),
        content: Text(l10n.ui_gallery_dialogBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.common_cancel)),
          AppButton(l10n.common_save, onPressed: () => Navigator.pop(ctx), size: AppButtonSize.medium, expand: false),
        ],
      ),
    );
  }

  void _showSheet() {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PosterTitle(l10n.ui_gallery_sheetTitle, size: 26),
            const SizedBox(height: AppSpacing.md),
            AppButton(l10n.common_save, onPressed: () => Navigator.pop(ctx), size: AppButtonSize.large),
          ],
        ),
      ),
    );
  }

  void _showSnack() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.ui_gallery_snack), action: SnackBarAction(label: context.l10n.common_retry, onPressed: () {})),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PosterTitle(title, size: 28),
            const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider()),
            ...children,
          ],
        ),
      );
}

class _Gap extends StatelessWidget {
  const _Gap();

  @override
  Widget build(BuildContext context) => const SizedBox(height: AppSpacing.md);
}
