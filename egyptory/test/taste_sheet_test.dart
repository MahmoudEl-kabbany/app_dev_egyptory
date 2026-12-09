import 'dart:io';

import 'package:egyptory/core/theme/app_theme.dart';
import 'package:egyptory/core/widgets/widgets.dart';
import 'package:egyptory/features/explore/widgets/place_photo.dart';
import 'package:egyptory/features/matching/widgets/taste_sheet.dart';
import 'package:egyptory/features/trips/logic/taste_catalog.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// A page with one button that opens the sheet and keeps what it returned.
class _Opener extends StatefulWidget {
  const _Opener({this.initial = const {}});
  final Set<String> initial;

  @override
  State<_Opener> createState() => _OpenerState();
}

class _OpenerState extends State<_Opener> {
  List<String>? result = ['unset'];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed: () async {
          final r = await showTasteSheet(context, cityName: 'Cairo', initial: widget.initial);
          setState(() => result = r);
        },
        child: const Text('open'),
      ),
    ),
  );
}

Future<_OpenerState> _open(WidgetTester tester, {Set<String> initial = const {}}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: _Opener(initial: initial),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return tester.state<_OpenerState>(find.byType(_Opener));
}

AppButton showButton(WidgetTester tester) => tester.widget<AppButton>(find.byKey(const ValueKey('tasteShow')));

Future<void> pick(WidgetTester tester, String id) async {
  final tile = find.byKey(ValueKey('taste_$id'));
  await tester.scrollUntilVisible(tile, 200, scrollable: find.byType(Scrollable).first);
  await tester.tap(tile);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('every taste has a place photo, and the file exists', () {
    for (final t in TasteCatalog.all) {
      final place = tastePhotoPlace[t.id];
      expect(place, isNotNull, reason: t.id);
      final asset = placePhotoAsset(place!, card: true);
      expect(asset, isNotNull, reason: '${t.id}: $place has no photo');
      expect(File(asset!).existsSync(), isTrue, reason: asset);
    }
  });

  testWidgets('poster header, every taste as a tile, the button locked until 3 picks', (tester) async {
    await _open(tester);
    expect(find.text('WHAT DO YOU LOVE?'), findsOneWidget);
    expect(find.text("Pick 3 or more. We'll rank Cairo's public plans by how well they fit you."), findsOneWidget);
    expect(find.text('Nothing picked yet'), findsOneWidget);
    expect(showButton(tester).label, 'Pick 3 more');
    expect(showButton(tester).onPressed, isNull);

    await pick(tester, 'street-food');
    await pick(tester, 'fatimid');
    expect(find.text('2 picked'), findsOneWidget);
    expect(showButton(tester).label, 'Pick 1 more');
    expect(showButton(tester).onPressed, isNull);

    await pick(tester, 'night');
    expect(showButton(tester).label, 'Show my matches');
    expect(showButton(tester).onPressed, isNotNull);

    // Tapping a picked tile un-picks it.
    await pick(tester, 'night');
    expect(showButton(tester).onPressed, isNull);
  });

  testWidgets('Show my matches returns the picks in catalog order', (tester) async {
    final page = await _open(tester);
    for (final id in ['night', 'street-food', 'fatimid']) {
      await pick(tester, id);
    }
    await tester.tap(find.byKey(const ValueKey('tasteShow')));
    await tester.pumpAndSettle();
    expect(page.result, ['fatimid', 'street-food', 'night']);
  });

  testWidgets('it opens with the saved tastes picked', (tester) async {
    final page = await _open(tester, initial: {'temples', 'nile', 'sunsets'});
    expect(find.text('3 picked'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tasteShow')));
    await tester.pumpAndSettle();
    expect(page.result, ['temples', 'sunsets', 'nile']);
  });

  testWidgets('Not now closes the sheet with no tastes', (tester) async {
    final page = await _open(tester);
    await pick(tester, 'temples');
    await tester.tap(find.byKey(const ValueKey('tasteNotNow')));
    await tester.pumpAndSettle();
    expect(page.result, isNull);
    expect(find.byType(TasteSheet), findsNothing);
  });
}
