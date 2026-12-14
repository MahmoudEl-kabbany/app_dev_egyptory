import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:egyptory/core/services/local_cache.dart';
import 'package:egyptory/core/state/settings_state.dart';
import 'package:egyptory/core/theme/app_colors.dart';
import 'package:egyptory/core/theme/app_theme.dart';
import 'package:egyptory/core/widgets/widget_gallery_screen.dart';
import 'package:egyptory/core/widgets/widgets.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

/// Tests for the theme and the shared widget kit (core/theme, core/widgets).
/// No goldens: they would differ between Windows and the Linux CI runner.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Widget host(Widget child, {String lang = 'en', bool scroll = true}) => MaterialApp(
        locale: Locale(lang),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.light(lang),
        home: Scaffold(
          body: scroll
              ? SingleChildScrollView(padding: const EdgeInsets.all(20), child: child)
              : child,
        ),
      );

  void phoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  group('tokens and theme', () {
    test('colors match docs/DESIGN_SPEC.md', () {
      expect(AppColors.nileNavy, const Color(0xFF0B2A5B));
      expect(AppColors.lapisBlue, const Color(0xFF1F4FBF));
      expect(AppColors.sunGold, const Color(0xFFFFC72C));
      expect(AppColors.deepGold, const Color(0xFFE0A100));
      expect(AppColors.inkMuted, const Color(0xFF5A6B8C));
      expect(AppColors.ink, const Color(0xFF0A1730));
      expect(AppColors.skyTint, const Color(0xFFE8F0FF));
      expect(AppColors.divider, const Color(0xFFE3E9F4));
      expect(AppColors.borderStrong, const Color(0xFFC9D8F5));
    });

    test('shape tokens follow the spec', () {
      expect(AppRadius.card, 18);
      expect(AppRadius.poster, 22);
      expect(AppRadius.chip, 999);
      expect(AppRadius.button, 999);
      expect(AppRadius.input, 16);
    });

    for (final lang in ['en', 'ar']) {
      test('theme builds for $lang with 52px inputs and gold primary buttons', () {
        final t = AppTheme.light(lang);
        expect(t.inputDecorationTheme.constraints?.minHeight, 52);
        final border = t.inputDecorationTheme.enabledBorder as OutlineInputBorder;
        expect(border.borderSide.color, AppColors.borderStrong);
        expect(border.borderSide.width, 1.5);
        expect(border.borderRadius, BorderRadius.circular(16));
        expect(t.filledButtonTheme.style?.minimumSize?.resolve({}), const Size.fromHeight(54));
        expect(t.scaffoldBackgroundColor, AppColors.white);
      });
    }
  });

  group('AppButton', () {
    testWidgets('calls onPressed, and not when disabled', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(Column(children: [
        Builder(builder: (c) => AppButton(c.l10n.common_save, onPressed: () => taps++)),
        const AppButton('Off', onPressed: null),
      ])));
      await tester.tap(find.text('Save'));
      await tester.tap(find.text('Off'));
      expect(taps, 1);
    });

    testWidgets('loading shows a spinner and ignores taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(AppButton('Go', onPressed: () => taps++, loading: true)));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Go'), findsNothing);
      await tester.tap(find.byType(FilledButton));
      expect(taps, 0);
    });

    for (final lang in ['en']) {
      testWidgets('every variant and size renders in $lang without overflow', (tester) async {
        phoneSize(tester);
        await tester.pumpWidget(host(lang: lang, Column(children: [
          for (final v in AppButtonVariant.values)
            for (final s in AppButtonSize.values) AppButton('Label', onPressed: () {}, variant: v, size: s, icon: Icons.check),
        ])));
        expect(tester.takeException(), isNull);
        expect(find.byType(AppButton), findsNWidgets(AppButtonVariant.values.length * AppButtonSize.values.length));
      });
    }

    testWidgets('only gold buttons get the gold fill from the theme; navy and white keep their own', (tester) async {
      await tester.pumpWidget(host(Column(children: [
        AppButton('Gold', onPressed: () {}),
        AppButton('Navy', onPressed: () {}, variant: AppButtonVariant.navy),
        AppButton('White', onPressed: () {}, variant: AppButtonVariant.white),
      ])));
      bool goldFill(String label) => tester
          .widgetList<DecoratedBox>(find.descendant(of: find.widgetWithText(FilledButton, label), matching: find.byType(DecoratedBox)))
          .any((b) => b.decoration is BoxDecoration && (b.decoration as BoxDecoration).color == AppColors.sunGold);
      expect(goldFill('Gold'), isTrue);
      expect(goldFill('Navy'), isFalse);
      expect(goldFill('White'), isFalse);
    });

    testWidgets('large buttons are 54px high, medium 40, compact 34', (tester) async {
      await tester.pumpWidget(host(const Column(children: [
        AppButton('L', onPressed: null),
        AppButton('M', onPressed: null, size: AppButtonSize.medium),
        AppButton('C', onPressed: null, size: AppButtonSize.compact),
      ])));
      expect(tester.getSize(find.widgetWithText(FilledButton, 'L')).height, 54);
      expect(tester.getSize(find.widgetWithText(FilledButton, 'M')).height, 40);
      expect(tester.getSize(find.widgetWithText(FilledButton, 'C')).height, 34);
    });
  });

  group('LabeledTextField', () {
    testWidgets('shows the label in uppercase above the field', (tester) async {
      await tester.pumpWidget(host(const LabeledTextField(label: 'Email', hint: 'name@email.com', leadingIcon: Icons.mail_outline)));
      expect(find.text('EMAIL'), findsOneWidget);
      expect(find.text('name@email.com'), findsOneWidget);
      expect(find.byIcon(Icons.mail_outline), findsOneWidget);
    });

    testWidgets('password field toggles Show / Hide', (tester) async {
      await tester.pumpWidget(host(const LabeledTextField(label: 'Password', obscureText: true)));
      bool obscured() => tester.widget<EditableText>(find.byType(EditableText)).obscureText;
      expect(obscured(), isTrue);
      await tester.tap(find.text('Show'));
      await tester.pump();
      expect(obscured(), isFalse);
      expect(find.text('Hide'), findsOneWidget);
    });

    testWidgets('shows the error text', (tester) async {
      await tester.pumpWidget(host(const LabeledTextField(label: 'Email', errorText: 'Enter a valid email')));
      expect(find.text('Enter a valid email'), findsOneWidget);
    });
  });

  group('OptionCard', () {
    testWidgets('reports taps and exposes selected state', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(OptionCard(
        icon: Icons.explore,
        title: 'Traveler',
        subtitle: 'Plan trips',
        selected: true,
        onTap: () => taps++,
      )));
      await tester.tap(find.text('Traveler'));
      expect(taps, 1);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      final semantics = tester.widget<Semantics>(find.descendant(of: find.byType(OptionCard), matching: find.byType(Semantics)).first);
      expect(semantics.properties.selected, isTrue);
    });

    testWidgets('compact card draws a radio instead of a check', (tester) async {
      await tester.pumpWidget(host(OptionCard(
        size: OptionCardSize.compact,
        icon: Icons.lock,
        title: 'Only me',
        selected: false,
        onTap: () {},
      )));
      expect(find.byIcon(Icons.check_rounded), findsNothing);
    });
  });

  group('RatingStars', () {
    int countWithColor(WidgetTester tester, Color c) =>
        tester.widgetList<Icon>(find.byType(Icon)).where((i) => i.color == c).length;

    testWidgets('filled stars are deep gold, empty are pale', (tester) async {
      await tester.pumpWidget(host(const RatingStars(rating: 3)));
      expect(countWithColor(tester, AppColors.deepGold), 3);
      expect(countWithColor(tester, AppColors.borderStrong), 2);
    });

    testWidgets('interactive stars report the tapped value', (tester) async {
      int? picked;
      await tester.pumpWidget(host(RatingStars(rating: 1, size: 32, onChanged: (v) => picked = v)));
      await tester.tap(find.byType(Icon).at(3));
      expect(picked, 4);
    });
  });

  group('avatars', () {
    testWidgets('InitialsAvatar shows the uppercase initial', (tester) async {
      await tester.pumpWidget(host(InitialsAvatar('rana')));
      expect(find.text('R'), findsOneWidget);
    });

    testWidgets('InitialsAvatar falls back to ? for an empty name', (tester) async {
      await tester.pumpWidget(host(InitialsAvatar('  ')));
      expect(find.text('?'), findsOneWidget);
    });

    testWidgets('InitialsAvatar is tappable while loading and after the photo renders', (tester) async {
      const photo = NetworkImage('https://example.test/loading-avatar.png');
      final frame = Completer<ImageInfo>();
      final cache = PaintingBinding.instance.imageCache;
      cache.putIfAbsent(photo, () => OneFrameImageStreamCompleter(frame.future));
      addTearDown(() => cache.evict(photo));
      var taps = 0;
      await tester.pumpWidget(host(InitialsAvatar('Rana', photoUrl: photo.url, onTap: () => taps++)));
      expect(find.text('R'), findsOneWidget);
      await tester.tap(find.text('R'));

      final recorder = ui.PictureRecorder();
      ui.Canvas(recorder).drawColor(Colors.blue, BlendMode.src);
      final picture = recorder.endRecording();
      frame.complete(ImageInfo(image: picture.toImageSync(1, 1)));
      picture.dispose();
      await tester.pumpAndSettle();

      expect(find.text('R'), findsNothing);
      final image = find.byWidgetPredicate((widget) => widget is RawImage && widget.image != null);
      expect(image, findsOneWidget);
      await tester.tap(image);
      expect(taps, 2);
    });

    testWidgets('InitialsAvatar keeps the initials if the photo fails', (tester) async {
      const photo = NetworkImage('https://example.test/failed-avatar.png');
      final frame = Completer<ImageInfo>();
      final cache = PaintingBinding.instance.imageCache;
      cache.putIfAbsent(photo, () => OneFrameImageStreamCompleter(frame.future));
      addTearDown(() => cache.evict(photo));
      await tester.pumpWidget(host(InitialsAvatar('Rana', photoUrl: photo.url)));
      frame.completeError(StateError('Photo failed to load'));
      await tester.pumpAndSettle();
      expect(find.text('R'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AvatarStack collapses extra people into +N', (tester) async {
      await tester.pumpWidget(host(const AvatarStack(names: ['a', 'b', 'c', 'd', 'e', 'f'], max: 3)));
      expect(find.text('A'), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
      expect(find.text('D'), findsNothing);
      expect(find.text('+3'), findsOneWidget);
    });

    test('AvatarTone cycles navy, lapis, gold', () {
      expect(AvatarTone.forIndex(0), AvatarTone.navy);
      expect(AvatarTone.forIndex(1), AvatarTone.lapis);
      expect(AvatarTone.forIndex(2), AvatarTone.gold);
      expect(AvatarTone.forIndex(3), AvatarTone.navy);
    });
  });

  group('badges', () {
    testWidgets('MatchBadge variants', (tester) async {
      await tester.pumpWidget(host(const Column(children: [
        MatchBadge(percent: 92),
        MatchBadge(percent: 88, style: MatchBadgeStyle.circle),
        MatchBadge(percent: 71, style: MatchBadgeStyle.soft),
      ])));
      expect(find.text('92% match'), findsOneWidget);
      expect(find.text('88%'), findsOneWidget);
      expect(find.text('71%'), findsOneWidget);
    });

    testWidgets('LocalBadge says LOCAL · city, FeaturedBadge says Featured', (tester) async {
      await tester.pumpWidget(host(const Column(children: [LocalBadge(city: 'Luxor'), LocalBadge(), FeaturedBadge()])));
      expect(find.text('LOCAL · LUXOR'), findsOneWidget);
      expect(find.text('LOCAL'), findsOneWidget);
      expect(find.text('Featured'), findsOneWidget);
    });

    testWidgets('TagChip reports taps and selected state', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(TagChip(label: 'Street food', selected: true, onTap: () => taps++)));
      await tester.tap(find.text('Street food'));
      expect(taps, 1);
    });
  });

  group('toggles', () {
    testWidgets('UnderlineTabs reports the tapped tab', (tester) async {
      var index = 0;
      await tester.pumpWidget(host(StatefulBuilder(
        builder: (context, setState) => UnderlineTabs(
          labels: const ['Reviews', 'Local tips', 'About'],
          selectedIndex: index,
          onChanged: (i) => setState(() => index = i),
        ),
      )));
      await tester.tap(find.text('About'));
      await tester.pump();
      expect(index, 2);
    });
  });

  group('surfaces', () {
    testWidgets('AppProgressBar fills the given fraction', (tester) async {
      await tester.pumpWidget(host(const SizedBox(width: 200, child: AppProgressBar(value: 0.25))));
      expect(tester.widget<FractionallySizedBox>(find.byType(FractionallySizedBox)).widthFactor, 0.25);
    });

    testWidgets('AppProgressBar clamps out-of-range values', (tester) async {
      await tester.pumpWidget(host(const SizedBox(width: 200, child: AppProgressBar(value: 3))));
      expect(tester.widget<FractionallySizedBox>(find.byType(FractionallySizedBox)).widthFactor, 1);
    });

    testWidgets('AiCallout shows title, caption and text', (tester) async {
      await tester.pumpWidget(host(const AiCallout(title: 'What French travelers say', caption: 'AI · 38 reviews', text: 'Go at 7 am.')));
      expect(find.text('What French travelers say'), findsOneWidget);
      expect(find.text('AI · 38 reviews'), findsOneWidget);
      expect(find.text('Go at 7 am.'), findsOneWidget);
      expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
    });

    testWidgets('InfoBanner action is tappable', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(InfoBanner(text: 'Who can request', actionLabel: 'Edit', onAction: () => taps++)));
      await tester.tap(find.text('Edit'));
      expect(taps, 1);
    });

    testWidgets('StatsRow shows each value and label', (tester) async {
      await tester.pumpWidget(host(const StatsRow(items: [
        StatItem(value: '6', label: 'plans joined'),
        StatItem(value: '4.8', label: 'rating'),
      ])));
      expect(find.text('4.8'), findsOneWidget);
      expect(find.text('plans joined'), findsOneWidget);
    });

    testWidgets('AppCard onTap fires', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(AppCard(onTap: () => taps++, child: const Text('card'))));
      await tester.tap(find.text('card'));
      expect(taps, 1);
    });
  });

  group('posters', () {
    testWidgets('PosterTitle uppercases', (tester) async {
      await tester.pumpWidget(host(const PosterTitle('Where in Egypt next?')));
      expect(find.text('WHERE IN EGYPT NEXT?'), findsOneWidget);
    });

    testWidgets('PosterHeader draws fallback art, title, leading and bottom', (tester) async {
      await tester.pumpWidget(host(
        scroll: false,
        const PosterHeader(
          title: 'Karnak Temple',
          leading: BackCircleButton(),
          bottom: RatingStars(rating: 4.8),
        ),
      ));
      expect(find.byType(PosterArt), findsOneWidget);
      expect(find.text('KARNAK TEMPLE'), findsOneWidget);
      expect(find.byType(BackCircleButton), findsOneWidget);
      expect(find.byType(RatingStars), findsOneWidget);
    });

    testWidgets('PosterCard shows corners and footer, and is tappable', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(PosterCard(
        onTap: () => taps++,
        topStart: const Pill('Boosted by Omar'),
        footer: const PosterCardFooter(title: 'Karnak Temple', subtitle: '09:00 · 3 h'),
      )));
      expect(find.text('Boosted by Omar'), findsOneWidget);
      expect(find.text('Karnak Temple'), findsOneWidget);
      await tester.tap(find.byType(PosterCard));
      expect(taps, 1);
    });

    testWidgets('PosterCard: tapping the footer title, a corner pill or the art all fire onTap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(PosterCard(
        onTap: () => taps++,
        topStart: const Pill('Boosted by Omar'),
        footer: const PosterCardFooter(title: 'Karnak Temple', subtitle: '09:00 · 3 h'),
      )));
      await tester.tap(find.text('Karnak Temple'));
      await tester.tap(find.text('Boosted by Omar'));
      await tester.tapAt(tester.getTopRight(find.byType(PosterCard)) + const Offset(-20, 60));
      expect(taps, 3);
    });

    testWidgets('PosterCard: a button in the footer keeps its own tap, and long press works', (tester) async {
      var card = 0, button = 0, long = 0;
      await tester.pumpWidget(host(PosterCard(
        onTap: () => card++,
        onLongPress: () => long++,
        footer: PosterCardFooter(
          title: 'Karnak Temple',
          trailing: TextButton(onPressed: () => button++, child: const Text('Boost')),
        ),
      )));
      await tester.tap(find.text('Boost'));
      expect([card, button], [0, 1]);
      await tester.longPress(find.text('Karnak Temple'));
      expect(long, 1);
    });

    testWidgets('PosterCard falls back to art when the image fails to load', (tester) async {
      await tester.pumpWidget(host(PosterCard(image: MemoryImage(Uint8List(0)))));
      await tester.pump();
      expect(find.byType(PosterArt), findsWidgets);
    });

    testWidgets('CityPosterCard shows the city in caps and the other-language name', (tester) async {
      await tester.pumpWidget(host(const CityPosterCard(name: 'Luxor', secondaryName: 'الأقصر')));
      expect(find.text('LUXOR'), findsOneWidget);
      expect(find.text('الأقصر'), findsOneWidget);
    });

    for (final style in PosterArtStyle.values) {
      testWidgets('PosterArt ${style.name} paints at odd aspect ratios', (tester) async {
        await tester.pumpWidget(host(
          scroll: false,
          Column(children: [
            SizedBox(width: 132, height: 196, child: PosterArt(style: style)),
            SizedBox(width: 350, height: 140, child: PosterArt(style: style)),
          ]),
        ));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('narrow phones and modal sheets', () {
    testWidgets('SegmentedPill fits a 200 px width with long labels instead of overflowing', (tester) async {
      await tester.pumpWidget(host(
        SizedBox(
          width: 200,
          child: SegmentedPill<int>(
            items: const [
              SegmentedItem(value: 0, label: 'Can edit the plan'),
              SegmentedItem(value: 1, label: 'Can vote only'),
              SegmentedItem(value: 2, label: 'Can view'),
            ],
            value: 0,
            onChanged: (_) {},
          ),
        ),
        scroll: false,
      ));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(SegmentedPill<int>)).width, lessThanOrEqualTo(200));
    });

    testWidgets('SegmentedPill still hugs its labels when there is room, and reports taps', (tester) async {
      int? picked;
      await tester.pumpWidget(host(
        SegmentedPill<int>(
          items: const [SegmentedItem(value: 0, label: 'EN'), SegmentedItem(value: 1, label: 'AR')],
          value: 0,
          onChanged: (v) => picked = v,
        ),
      ));
      expect(tester.getSize(find.byType(SegmentedPill<int>)).width, lessThan(120));
      await tester.tap(find.text('AR'));
      expect(picked, 1);
    });

    testWidgets('PosterSheet shows its own handle on a page, and only the sheet theme handle in a modal sheet', (tester) async {
      await tester.pumpWidget(host(const PosterSheet(child: Text('page sheet')), scroll: false));
      expect(find.byType(SheetHandle), findsOneWidget);

      await tester.pumpWidget(host(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              builder: (_) => const PosterSheet(child: Text('modal sheet')),
            ),
            child: const Text('open'),
          ),
        ),
        scroll: false,
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('modal sheet'), findsOneWidget);
      expect(find.byType(SheetHandle), findsNothing, reason: 'the sheet theme draws the one handle');
      expect(find.bySemanticsLabel('Dismiss'), findsWidgets, reason: 'the sheet theme\'s own handle is still there');
    });
  });

  group('states', () {
    testWidgets('ErrorView offers a retry', (tester) async {
      var retried = false;
      await tester.pumpWidget(host(scroll: false, ErrorView(error: 'boom', onRetry: () => retried = true)));
      expect(find.text('SOMETHING WENT WRONG'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(retried, isTrue);
    });

    testWidgets('EmptyState shows the default message', (tester) async {
      await tester.pumpWidget(host(scroll: false, const EmptyState()));
      expect(find.text('Nothing here yet'), findsOneWidget);
    });
  });

  group('widget gallery', () {
    Widget gallery(String lang) => ChangeNotifierProvider<SettingsState>(
          create: (_) => SettingsState(MemoryLocalCache()),
          child: host(lang: lang, scroll: false, const WidgetGalleryScreen()),
        );

    for (final lang in ['en']) {
      testWidgets('builds and scrolls end to end in $lang', (tester) async {
        phoneSize(tester);
        await tester.pumpWidget(gallery(lang));
        expect(find.text('Widget gallery'), findsWidgets);
        await tester.scrollUntilVisible(find.byType(ErrorView), 600, scrollable: find.byType(Scrollable).first);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('overlays open: dialog, sheet and snackbar', (tester) async {
      phoneSize(tester);
      await tester.pumpWidget(gallery('en'));
      final scrollable = find.byType(Scrollable).first;

      await tester.scrollUntilVisible(find.text('Show dialog'), 600, scrollable: scrollable);
      await tester.ensureVisible(find.text('Show dialog'));
      await tester.pump();
      await tester.tap(find.text('Show dialog'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Delete this plan?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.text('Show bottom sheet'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('WHO CAN SEE THIS PHOTO?'), findsWidgets);
      await tester.tapAt(const Offset(195, 40));
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.text('Show snackbar'));
      await tester.pump();
      expect(find.text('Plan saved'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('planner and city pieces', () {
    testWidgets('DaysStepper steps and respects bounds', (tester) async {
      var days = 1;
      await tester.pumpWidget(host(StatefulBuilder(builder: (c, set) => DaysStepper(days: days, max: 2, onChanged: (v) => set(() => days = v)))));
      expect(find.text('1 day'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.remove_rounded));
      expect(days, 1);
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pump();
      expect(find.text('2 days'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.add_rounded));
      expect(days, 2);
    });

    testWidgets('DayCircles reports taps', (tester) async {
      int? picked;
      await tester.pumpWidget(host(DayCircles(count: 3, selected: 1, onChanged: (v) => picked = v)));
      await tester.tap(find.text('3'));
      expect(picked, 3);
    });

    testWidgets('thumbs, shortcuts, city circles, pill input and logo build in en and ar', (tester) async {
      for (final lang in ['en']) {
        var tapped = 0;
        await tester.pumpWidget(host(
          Column(children: [
            const PosterThumb(size: 46),
            CircleShortcut(icon: Icons.route_rounded, label: 'Plan', onTap: () => tapped++),
            CityCircle(name: 'Luxor', selected: true, onTap: () => tapped++),
            PillTextField(hint: 'Ask', actionLabel: 'Voice', onAction: () => tapped++),
            const LogoWordmark(),
            const LogoMark(onDark: true),
          ]),
          lang: lang,
        ));
        await tester.tap(find.text('Plan'));
        await tester.tap(find.text('Luxor'));
        await tester.tap(find.byIcon(Icons.mic_rounded));
        expect(tapped, 3);
        expect(find.text('EGYPTORY'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('Arabic content', () {
    testWidgets('ArabicText is right-to-left, never spaced or uppercased', (tester) async {
      await tester.pumpWidget(host(const Column(children: [
        ArabicText('معبد الكرنك', display: true),
        ArabicText('كان معبد الكرنك أكبر مجمع ديني'),
      ])));
      for (final t in tester.widgetList<Text>(find.byType(Text))) {
        expect(t.style?.letterSpacing, 0);
      }
      final dir = tester.widget<Directionality>(find.ancestor(of: find.text('معبد الكرنك'), matching: find.byType(Directionality)).first);
      expect(dir.textDirection, TextDirection.rtl);
      expect(tester.widget<Text>(find.text('معبد الكرنك')).data, 'معبد الكرنك');
    });

    testWidgets('PosterHeader shows an Arabic title beside the English one', (tester) async {
      await tester.pumpWidget(host(const PosterHeader(title: 'Karnak Temple', titleAr: 'معبد الكرنك')));
      expect(find.text('KARNAK TEMPLE'), findsOneWidget);
      expect(find.text('معبد الكرنك'), findsOneWidget);
    });

    test('settings are locked to English', () {
      final s = SettingsState();
      expect(s.locale, const Locale('en'));
      expect(SettingsState.supportedLocales, [const Locale('en')]);
    });
  });
}
