import 'dart:convert';

import 'package:egyptory/core/services/location_service.dart';
import 'package:egyptory/core/services/osrm_service.dart';
import 'package:egyptory/core/theme/app_theme.dart';
import 'package:egyptory/features/planner/widgets/osrm_check_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

const _karnak = LatLng(25.7188, 32.6573);
const _temple = LatLng(25.6995, 32.6390);

/// What the public server really returned for Karnak -> Luxor Temple, for
/// both `foot` and `driving` (identical): 3244.8 m in 227.9 s.
http.Response _driving(http.Request req) {
  final q = req.url.queryParameters['annotations'] ?? '';
  return http.Response(
    jsonEncode({
      'code': 'Ok',
      if (q.contains('duration'))
        'durations': [
          [0, 227.9],
          [201.7, 0],
        ],
      if (q.contains('distance'))
        'distances': [
          [0, 3244.8],
          [2937.4, 0],
        ],
    }),
    200,
  );
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('OsrmService.roadDistanceMatrix', () {
    test('asks for annotations=distance and returns whole meters', () async {
      Uri? asked;
      final osrm = OsrmService(
        client: MockClient((req) async {
          asked = req.url;
          return _driving(req);
        }),
      );
      final m = await osrm.roadDistanceMatrix([_karnak, _temple]);
      expect(m, [
        [0, 3245],
        [2937, 0],
      ]);
      expect(asked!.queryParameters['annotations'], 'distance');
      expect(asked!.path, contains('32.6573,25.7188;32.639,25.6995'));
    });

    test('a pair the server cannot connect is "unreachable"', () async {
      final osrm = OsrmService(
        client: MockClient((_) async => http.Response(
              jsonEncode({
                'distances': [
                  [0, null],
                  [null, 0],
                ],
              }),
              200,
            )),
      );
      final m = await osrm.roadDistanceMatrix([_karnak, _temple]);
      expect(m[0][1], OsrmService.unreachableMeters);
      expect(OsrmService.walkMinutesFromMeters(m[0][1]), 9999);
    });

    test('server error falls back to straight-line meters', () async {
      final osrm = OsrmService(client: MockClient((_) async => http.Response('nope', 500)));
      final m = await osrm.roadDistanceMatrix([_karnak, _temple]);
      expect(m[0][0], 0);
      expect(m[0][1], Geo.meters(_karnak, _temple).round());
      expect(m[1][0], m[0][1]);
    });

    test('an unreachable network falls back too', () async {
      final osrm = OsrmService(client: MockClient((_) async => throw http.ClientException('offline')));
      final m = await osrm.roadDistanceMatrix([_karnak, _temple]);
      expect(m[0][1], Geo.meters(_karnak, _temple).round());
    });

    test('0 or 1 points need no request', () async {
      final osrm = OsrmService(client: MockClient((_) async => throw StateError('no request expected')));
      expect(await osrm.roadDistanceMatrix(const []), isEmpty);
      expect(await osrm.roadDistanceMatrix([_karnak]), [
        [0],
      ]);
    });

    test('walking minutes are distance / 83 m per min, rounded up', () {
      expect(OsrmService.walkMinutesFromMeters(0), 0);
      expect(OsrmService.walkMinutesFromMeters(83), 1);
      expect(OsrmService.walkMinutesFromMeters(84), 2);
      expect(OsrmService.walkMinutesFromMeters(3245), 40);
    });

    test('walkingMatrix keeps its existing behaviour', () async {
      final osrm = OsrmService(client: MockClient((req) async => _driving(req)));
      expect(await osrm.walkingMatrix([_karnak, _temple]), [
        [0, 4],
        [4, 0],
      ]);
    });
  });

  group('OsrmService.roadDistances', () {
    test('a real answer says fromServer', () async {
      final osrm = OsrmService(client: MockClient((req) async => _driving(req)));
      final r = await osrm.roadDistances([_karnak, _temple]);
      expect(r.fromServer, isTrue);
      expect(r.meters, [
        [0, 3245],
        [2937, 0],
      ]);
    });

    test('a server error, an exception and a malformed body are fallbacks', () async {
      for (final client in [
        MockClient((_) async => http.Response('nope', 500)),
        MockClient((_) async => throw http.ClientException('offline')),
        MockClient((_) async => http.Response('{"oops":1}', 200)),
      ]) {
        final r = await OsrmService(client: client).roadDistances([_karnak, _temple]);
        expect(r.fromServer, isFalse);
        expect(r.meters[0][1], Geo.meters(_karnak, _temple).round());
      }
    });

    test('roadDistanceMatrix gives the same numbers', () async {
      final osrm = OsrmService(client: MockClient((req) async => _driving(req)));
      expect(await osrm.roadDistanceMatrix([_karnak, _temple]), (await osrm.roadDistances([_karnak, _temple])).meters);
    });
  });

  group('OsrmCheckResult', () {
    test('driving-like durations are flagged, walking-like ones are not', () {
      const driving = OsrmCheckResult(osrmMinutes: 4, roadMeters: 3245, straightMeters: 2700);
      expect(driving.walkFromRoadMinutes, 40);
      expect(driving.durationLooksLikeWalking, isFalse);
      const walking = OsrmCheckResult(osrmMinutes: 38, roadMeters: 3245, straightMeters: 2700);
      expect(walking.durationLooksLikeWalking, isTrue);
    });
  });

  testWidgets('the debug tile shows durations, distances and the straight-line estimate', (tester) async {
    tester.view.physicalSize = const Size(600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Provider<OsrmService>.value(
        value: OsrmService(client: MockClient((req) async => _driving(req))),
        child: MaterialApp(
          theme: AppTheme.light('en'),
          home: const Scaffold(body: SingleChildScrollView(child: OsrmCheckTile())),
        ),
      ),
    );
    await tester.tap(find.text('Check Karnak → Luxor Temple'));
    await tester.pumpAndSettle();

    expect(find.textContaining('OSRM foot duration: 4 min'), findsOneWidget);
    expect(find.textContaining('OSRM road distance: 3245 m → 40 min at 83 m/min'), findsOneWidget);
    expect(find.textContaining('Straight line:'), findsOneWidget);
    expect(find.textContaining('foot profile is ignored'), findsOneWidget);
  });
}
