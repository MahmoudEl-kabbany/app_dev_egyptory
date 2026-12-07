import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/services/gemini_client.dart';
import 'package:egyptory/core/services/osrm_service.dart';
import 'package:egyptory/core/theme/app_theme.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/planner/gemini_planner_service.dart';
import 'package:egyptory/features/planner/route_optimizer.dart' show ScheduledStop;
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
    expect(find.textContaining('Gemini fallback reason: forced'), findsOneWidget);
    expect(find.textContaining('Candidates sent to Gemini:'), findsOneWidget);
    expect(find.textContaining('No featured restaurant added'), findsOneWidget);
    expect(find.textContaining('Totals: travel'), findsOneWidget);
    expect(find.textContaining('in hot hours'), findsOneWidget);
    expect(find.textContaining('waiting'), findsWidgets);
    expect(find.textContaining('Karnak'), findsWidgets);
    expect(find.textContaining('Taxi recommended'), findsOneWidget);
  });

  test('describePlan with nothing planned says so', () {
    expect(describePlan(const PlanDebug()), contains('No stops.'));
  });

  test('describePlan prints the fallback reason, the candidate count and the first 200 characters of the prompt', () {
    final text = describePlan(PlanDebug(fallbackReason: 'timeout (no reply within 8s)', candidatesSent: 12, prompt: 'q' * 500));
    expect(text, contains('Gemini fallback reason: timeout (no reply within 8s)'));
    expect(text, contains('Candidates sent to Gemini: 12'));
    expect(text, contains('q' * 200));
    expect(text, isNot(contains('q' * 201)));
  });

  group('plan totals', () {
    Place spot(String id, {bool outdoor = true}) => Place(
          id: id,
          cityId: 'luxor',
          nameEn: id,
          nameAr: id,
          location: const GeoPoint(25, 32),
          outdoor: outdoor,
        );

    ScheduledStop stop(String id, {required int arrive, required int start, required int leave, int travel = 0, bool outdoor = true}) =>
        ScheduledStop(place: spot(id, outdoor: outdoor), arriveMin: arrive, startMin: start, leaveMin: leave, travelMinFromPrev: travel);

    test('travel minutes add up', () {
      final d = PlanDebug(scheduled: [
        stop('a', arrive: 540, start: 540, leave: 600),
        stop('b', arrive: 615, start: 615, leave: 660, travel: 15),
        stop('c', arrive: 700, start: 700, leave: 760, travel: 40),
      ]);
      expect(d.totalTravelMin, 55);
    });

    test('waiting minutes add up (doors opening, meal slots)', () {
      final d = PlanDebug(scheduled: [
        stop('a', arrive: 540, start: 540, leave: 600),
        stop('b', arrive: 615, start: 720, leave: 780, travel: 15),
        stop('c', arrive: 790, start: 800, leave: 860, travel: 10),
      ]);
      expect(d.totalWaitMin, 115);
    });

    test('hot minutes are outdoor visit time inside 11:00-16:00 only', () {
      final d = PlanDebug(scheduled: [
        stop('early', arrive: 540, start: 540, leave: 690), // 09:00-11:30: 30 min hot
        stop('midday', arrive: 700, start: 700, leave: 760), // 60 hot
        stop('late', arrive: 930, start: 930, leave: 1020), // 15:30-17:00: 30 hot
        stop('indoors', arrive: 770, start: 770, leave: 830, outdoor: false), // indoor: none
        stop('evening', arrive: 1080, start: 1080, leave: 1140), // 18:00: none
      ]);
      expect(d.totalHotMin, 120);
    });

    test('an empty plan has zero totals and prints no totals line', () {
      const empty = PlanDebug();
      expect([empty.totalTravelMin, empty.totalHotMin, empty.totalWaitMin], [0, 0, 0]);
      expect(describePlan(empty), isNot(contains('Totals:')));
    });
  });
}
