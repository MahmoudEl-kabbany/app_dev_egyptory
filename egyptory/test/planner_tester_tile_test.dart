import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/services/gemini_client.dart';
import 'package:egyptory/core/services/osrm_service.dart';
import 'package:egyptory/core/theme/app_theme.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/planner/gemini_planner_service.dart';
import 'package:egyptory/features/planner/widgets/planner_tester_tile.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

OpeningHours daily(int open, int close) =>
    OpeningHours({for (final d in OpeningHours.days) d: [OpenWindow(open, close)]});

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('the tester plans a day with the code picker and reports every decision', (tester) async {
    tester.view.physicalSize = const Size(700, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = Db(FakeFirebaseFirestore());
    for (final p in [
      Place(id: 'karnak', cityId: 'luxor', nameEn: 'Karnak', nameAr: 'k', location: const GeoPoint(25.7188, 32.6573), avgVisitMin: 120, hours: daily(360, 1050), tags: const ['temples']),
      Place(id: 'souk', cityId: 'luxor', nameEn: 'Souk', nameAr: 's', location: const GeoPoint(25.6990, 32.6400), avgVisitMin: 60, hours: daily(540, 1380), tags: const ['bazaars']),
    ]) {
      await db.places.doc(p.id).set(p);
    }

    // OSRM answers with a 3 km road distance: a taxi leg.
    final osrm = OsrmService(
      client: MockClient((req) async => http.Response(
            jsonEncode({
              'distances': [
                [0, 3000],
                [3000, 0],
              ],
            }),
            200,
          )),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<PlacesRepository>(create: (_) => PlacesRepository(db)),
          Provider<GeminiClient>(create: (_) => GeminiClient()),
          Provider<OsrmService>.value(value: osrm),
        ],
        child: MaterialApp(
          theme: AppTheme.light('en'),
          home: const Scaffold(body: SingleChildScrollView(child: PlannerTesterTile())),
        ),
      ),
    );

    // All 15 taste chips are there.
    expect(find.byType(FilterChip), findsNWidgets(15));
    await tester.tap(find.text('Temples'));
    await tester.tap(find.text('Force the code picker (skip Gemini)'));
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.text('Plan this day'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();

    expect(find.textContaining('Picked by: the code picker'), findsOneWidget);
    expect(find.textContaining('No featured restaurant added'), findsOneWidget);
    expect(find.textContaining('Karnak'), findsWidgets);
    expect(find.textContaining('Taxi recommended'), findsOneWidget);
  });

  test('describePlan with nothing planned says so', () {
    expect(describePlan(const PlanDebug()), contains('No stops.'));
  });
}
