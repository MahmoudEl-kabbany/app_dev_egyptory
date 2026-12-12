import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/services/gemini_client.dart';
import 'package:egyptory/core/services/location_service.dart';
import 'package:egyptory/core/services/osrm_service.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/explore/explore_providers.dart';
import 'package:egyptory/features/planner/gemini_planner_service.dart';
import 'package:egyptory/features/planner/planner_service.dart';
import 'package:egyptory/features/planner/route_optimizer.dart'
    show ScheduledStop;
import 'package:egyptory/features/planner/stop_reasons.dart';
import 'package:egyptory/features/planner/taste_picker.dart';
import 'package:egyptory/features/planner/widgets/planner_tester_tile.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

final monday = DateTime(2026, 1, 5);

int hm(int h, [int m = 0]) => h * 60 + m;

GeoPoint at(double km) => GeoPoint(25.0 + km * 0.009, 32.0);

OpeningHours daily(int open, int close) => OpeningHours({
  for (final d in OpeningHours.days) d: [OpenWindow(open, close)],
});

Place sight(
  String id, {
  double km = 0,
  int visit = 60,
  List<String> tags = const [],
  PlaceType type = PlaceType.monument,
}) => Place(
  id: id,
  cityId: 'luxor',
  nameEn: 'Name $id',
  nameAr: id,
  location: at(km),
  type: type,
  avgVisitMin: visit,
  tags: tags,
  eras: const ['ERA-SECRET'],
  ratingAvg: 4.7,
  descriptionEn: 'DESCRIPTION-SECRET of $id',
  hours: daily(hm(6), hm(23)),
);

Place featuredRestaurant(String id) => Place(
  id: id,
  cityId: 'luxor',
  nameEn: 'Name $id',
  nameAr: id,
  location: at(0.3),
  type: PlaceType.restaurant,
  featured: true,
  tags: const ['street-food'],
  avgVisitMin: 60,
  hours: daily(hm(8), hm(23)),
);

Future<List<List<int>>> straight(List<LatLng> pts) async => [
  for (final a in pts)
    [for (final b in pts) a == b ? 0 : Geo.meters(a, b).round()],
];

class FixedPicker extends TastePicker {
  FixedPicker(this.ids, [this.source = PickSource.gemini]);
  final List<String> ids;
  final PickSource source;
  @override
  Future<PickResult> pickWithSource(PickRequest request) async =>
      PickResult(ids, source);
}

Trip trip({bool noFeatured = false}) => Trip(
  id: 't',
  cityId: 'luxor',
  title: 'Test',
  startDate: monday,
  organizerId: 'u',
  pace: Pace.medium,
  noFeatured: noFeatured,
  mergedTastes: const ['temples', 'street-food'],
);

PlanRequest request({bool noFeatured = false}) => PlanRequest(
  trip: trip(noFeatured: noFeatured),
  dayIndex: 0,
  memberTastes: const [
    ['temples', 'street-food'],
    ['temples'],
  ],
);

String reasonsJson(Map<String, String> byId) => jsonEncode({
  'reasons': [
    for (final e in byId.entries) {'id': e.key, 'reason': e.value},
  ],
});

void main() {
  late FakeFirebaseFirestore firestore;
  late Db db;
  late PlacesRepository repo;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    db = Db(firestore);
    repo = PlacesRepository(db);
    for (final p in [
      sight('a', km: 0, visit: 120, tags: const ['temples']),
      sight('b', km: 0.5, visit: 60, tags: const ['temples']),
      sight('c', km: 1.0, visit: 60, tags: const ['street-food']),
      featuredRestaurant('terrace'),
    ]) {
      await db.places.doc(p.id).set(p);
    }
  });

  /// A service whose picker says "Gemini" and whose reasoner answers with [call].
  GeminiPlannerService service({
    GeminiCall? call,
    PickSource source = PickSource.gemini,
    Duration timeout = const Duration(seconds: 2),
    bool enabled = true,
    bool withReasoner = true,
  }) => GeminiPlannerService(
    places: repo,
    picker: FixedPicker(['a', 'b', 'c'], source),
    matrix: straight,
    restaurants: (_) async => [
      Restaurant(
        id: 'terrace-row',
        ownerId: 'owner',
        placeId: 'terrace',
        cityId: 'luxor',
        name: 'Terrace',
        featuredUntil: DateTime.now().add(const Duration(days: 30)),
      ),
    ],
    reasoner: withReasoner && call != null
        ? StopReasoner(call: call, timeout: timeout, enabled: enabled)
        : null,
  );

  /// A reply with a good reason for every stop of [debug].
  String goodReply(PlanDebug debug) => reasonsJson({
    for (final s in debug.scheduled)
      s.place.id: 'Fits the group because of ${s.place.id}.',
  });

  Future<PlanDebug> baseline() => service().generateDetailed(request());

  group('valid reasons', () {
    test('are attached to the right stops, in Stop.reason', () async {
      final base = await baseline();
      final debug = await service(call: (_, _) async => goodReply(base))
          .generateDetailed(request());
      expect(debug.reasonsFailure, isNull);
      expect(debug.reasons.keys.toSet(), {
        for (final s in base.scheduled) s.place.id,
      });
      for (final stop in debug.stops) {
        expect(
          stop.reason,
          'Fits the group because of ${stop.placeId}.',
          reason: stop.placeId,
        );
        expect(
          debug.reasons[stop.placeId],
          'Fits the group because of ${stop.placeId}.',
        );
      }
    });

    test('Stop.note is left exactly as it was: only taxi, heat, featured and wait notes', () async {
      final base = await baseline();
      final debug = await service(call: (_, _) async => goodReply(base))
          .generateDetailed(request());
      for (var i = 0; i < debug.stops.length; i++) {
        expect(debug.stops[i].note, base.stops[i].note, reason: debug.stops[i].placeId);
        expect(debug.stops[i].note ?? '', isNot(contains('Fits the group')));
      }
      // At least one stop had a note (the featured restaurant is labelled), so both shapes are covered.
      expect(base.stops.any((s) => s.note != null), isTrue);
      expect(base.stops.any((s) => s.note == null), isTrue);
      // And with no reasons, nothing is in Stop.reason.
      expect(base.stops.every((s) => s.reason == null), isTrue);
    });

    test(
      'the plan is unchanged: same stops, order, times and durations',
      () async {
        final base = await baseline();
        final debug = await service(call: (_, _) async => goodReply(base))
            .generateDetailed(request());
        expect(
          [for (final s in debug.stops) s.placeId],
          [for (final s in base.stops) s.placeId],
        );
        expect(
          [for (final s in debug.stops) s.startTime],
          [for (final s in base.stops) s.startTime],
        );
        expect(
          [for (final s in debug.stops) s.durationMin],
          [for (final s in base.stops) s.durationMin],
        );
        expect(
          [for (final s in debug.stops) s.order],
          [for (final s in base.stops) s.order],
        );
        expect(
          [for (final s in debug.stops) s.isFeatured],
          [for (final s in base.stops) s.isFeatured],
        );
      },
    );

    test('the Featured label survives: the stop is still featured and its note is still just the label', () async {
      final base = await baseline();
      expect(base.featuredInserted, isTrue);
      final debug = await service(call: (_, _) async => goodReply(base))
          .generateDetailed(request());
      final featured = debug.stops.firstWhere((s) => s.placeId == 'terrace');
      expect(featured.isFeatured, isTrue);
      expect(featured.note, contains('Featured'));
      expect(featured.reason, isNotNull);
      expect(featured.note, isNot(contains(featured.reason!)));
    });

    test(
      'generatePlan returns the same stops with the reasons in Stop.reason',
      () async {
        final base = await baseline();
        final stops = await service(call: (_, _) async => goodReply(base))
            .generatePlan(request());
        expect(
          stops.every((s) => s.reason!.startsWith('Fits the group') && !(s.note ?? '').contains('Fits the group')),
          isTrue,
        );
      },
    );

    test('surrounding spaces are trimmed', () async {
      final base = await baseline();
      final reply = reasonsJson({
        for (final s in base.scheduled) s.place.id: '  Nice.  ',
      });
      final debug = await service(call: (_, _) async => reply)
          .generateDetailed(request());
      expect(debug.reasons.values.every((r) => r == 'Nice.'), isTrue);
    });
  });

  group('any problem gives a plan with no reasons and no throw', () {
    Future<void> expectNone(
      GeminiCall call,
      String failureContains, {
      Duration timeout = const Duration(seconds: 2),
    }) async {
      final base = await baseline();
      final debug = await service(
        call: call,
        timeout: timeout,
      ).generateDetailed(request());
      expect(debug.reasons, isEmpty);
      expect(debug.reasonsFailure, contains(failureContains));
      // The plan is the plain one: same stops and the same notes as with no reasoner.
      expect(
        [for (final s in debug.stops) s.placeId],
        [for (final s in base.stops) s.placeId],
      );
      expect(
        [for (final s in debug.stops) s.note],
        [for (final s in base.stops) s.note],
      );
      expect(debug.source, PickSource.gemini);
    }

    Future<Map<String, String>> allReasons() async {
      final base = await baseline();
      return {for (final s in base.scheduled) s.place.id: 'A fine reason.'};
    }

    test('an unknown id', () async {
      final ok = await allReasons();
      await expectNone(
        (_, _) async => reasonsJson({...ok, 'not-a-stop': 'Hmm.'}),
        'unknown id',
      );
    });

    test('a duplicate id', () async {
      final ok = await allReasons();
      final first = ok.keys.first;
      final reply = jsonEncode({
        'reasons': [
          for (final e in ok.entries) {'id': e.key, 'reason': e.value},
          {'id': first, 'reason': 'Twice.'},
        ],
      });
      await expectNone((_, _) async => reply, 'duplicate');
    });

    test('an empty reason (even a blank one)', () async {
      final ok = await allReasons();
      await expectNone(
        (_, _) async => reasonsJson({...ok, ok.keys.first: ''}),
        'empty reason',
      );
      await expectNone(
        (_, _) async => reasonsJson({...ok, ok.keys.first: '   '}),
        'empty reason',
      );
    });

    test('a reason over 140 characters (141 fails, 140 is fine)', () async {
      final ok = await allReasons();
      await expectNone(
        (_, _) async => reasonsJson({...ok, ok.keys.first: 'x' * 141}),
        'too long',
      );
      final debug = await service(
        call: (_, _) async => reasonsJson({...ok, ok.keys.first: 'x' * 140}),
      ).generateDetailed(request());
      expect(debug.reasons, hasLength(ok.length));
    });

    test('bad JSON', () async {
      await expectNone(
        (_, _) async => 'Here are your reasons: ...',
        'unparseable',
      );
    });

    test('JSON of the wrong shape', () async {
      await expectNone((_, _) async => '{"reasons": "none"}', 'unparseable');
      await expectNone(
        (_, _) async => '{"reasons": [{"id": 1, "reason": "x"}]}',
        'unparseable',
      );
      await expectNone((_, _) async => '[]', 'missing stop');
    });

    test('a stop with no reason means none at all (never partial)', () async {
      final ok = await allReasons();
      final partial = Map.of(ok)..remove(ok.keys.first);
      await expectNone((_, _) async => reasonsJson(partial), 'missing stop');
    });

    test('a timeout', () async {
      await expectNone(
        (_, _) => Completer<String>().future,
        'timeout',
        timeout: const Duration(milliseconds: 20),
      );
    });

    test('an exception (async and synchronous)', () async {
      await expectNone(
        (_, _) async => throw StateError('quota exceeded'),
        'exception StateError',
      );
      await expectNone(
        (_, _) => throw ArgumentError('no model'),
        'ArgumentError',
      );
    });

    test(
      'the raw reply is in the failure, trimmed to 300 characters',
      () async {
        final debug = await service(call: (_, _) async => 'z' * 1000)
            .generateDetailed(request());
        expect(debug.reasonsFailure, contains('z' * 300));
        expect(debug.reasonsFailure, isNot(contains('z' * 301)));
      },
    );

    test('the failure is printed to the console', () async {
      final lines = <String>[];
      final old = debugPrint;
      debugPrint = (String? m, {int? wrapWidth}) => lines.add(m ?? '');
      addTearDown(() => debugPrint = old);
      await service(call: (_, _) async => throw StateError('boom'))
          .generateDetailed(request());
      expect(
        lines.join('\n'),
        contains('AI reasons failed: exception StateError'),
      );
    });
  });

  group('when the call is skipped', () {
    test('the code picker chose the places (Gemini failed or was forced off): no call', () async {
      var calls = 0;
      final debug = await service(
        source: PickSource.code,
        call: (_, _) async {
          calls++;
          return '{}';
        },
      ).generateDetailed(request());
      expect(calls, 0);
      expect(debug.reasons, isEmpty);
      expect(debug.reasonsFailure, contains('skipped'));
      expect(debug.stops, isNotEmpty);
    });

    test('with the real fallback chain: Gemini failing for the picks means no reasons call', () async {
      var reasonCalls = 0;
      final svc = GeminiPlannerService(
        places: repo,
        picker: FallbackTastePicker(
          GeminiTastePicker(call: (_, _) async => throw StateError('down')),
          CodeTastePicker(),
        ),
        matrix: straight,
        restaurants: (_) async => const [],
        reasoner: StopReasoner(
          call: (_, _) async {
            reasonCalls++;
            return '{}';
          },
        ),
      );
      final debug = await svc.generateDetailed(request());
      expect(debug.source, PickSource.code);
      expect(reasonCalls, 0);
    });

    test('switched off with the enabled flag: no call', () async {
      var calls = 0;
      final debug = await service(
        enabled: false,
        call: (_, _) async {
          calls++;
          return '{}';
        },
      ).generateDetailed(request());
      expect(calls, 0);
      expect(debug.reasonsFailure, contains('switched off'));
    });

    test('with no reasoner: no reasons, plan unchanged', () async {
      final debug = await baseline();
      expect(debug.reasons, isEmpty);
      expect(debug.reasonsFailure, contains('no reasoner'));
    });

    test('the default is on', () {
      expect(stopReasonsEnabled, isTrue);
      expect(stopReasonsTimeout, const Duration(seconds: 6));
      expect(maxReasonChars, 140);
    });

    test('one call only, whatever the number of stops', () async {
      var calls = 0;
      final base = await baseline();
      await service(
        call: (_, _) async {
          calls++;
          return goodReply(base);
        },
      ).generateDetailed(request());
      expect(calls, 1);
    });
  });

  group('the prompt', () {
    test('has the stop ids, names, types, tags, start times, tastes and conflicts, and nothing else', () async {
      String? prompt;
      Object? schemaSeen;
      final base = await baseline();
      await service(
        call: (p, schema) async {
          prompt = p;
          schemaSeen = schema;
          return goodReply(base);
        },
      ).generateDetailed(request());

      expect(prompt, isNotNull);
      for (final s in base.scheduled) {
        expect(prompt, contains(s.place.id));
        expect(prompt, contains(s.place.nameEn));
        expect(prompt, contains(s.place.type.name));
      }
      for (final s in base.stops) {
        expect(prompt, contains(s.startTime!));
      }
      expect(prompt, contains('temples'));
      expect(prompt, contains('street-food'));
      expect(
        prompt,
        contains('Where the group disagrees: 1 of 2 picked Street food'),
      );
      expect(
        prompt,
        contains('ONE friendly, specific sentence of at most 18 words'),
      );
      expect(
        prompt,
        contains('Do not mention times, distances, prices or opening hours'),
      );
      expect(prompt, contains('Do not change, reorder or add stops'));
      expect(prompt, contains('never hide that'));
      // Facts the code did not hand over stay out: descriptions, eras, ratings, visit lengths.
      expect(prompt, isNot(contains('DESCRIPTION-SECRET')));
      expect(prompt, isNot(contains('ERA-SECRET')));
      expect(prompt, isNot(contains('4.7')));
      expect(prompt, isNot(contains('min')));
      expect(schemaSeen, isNotNull);
    });

    test('says which stop is featured', () async {
      final base = await baseline();
      final prompt = buildReasonsPrompt(base.scheduled, const [
        'temples',
      ], const []);
      final terraceLine = prompt
          .split('\n')
          .firstWhere((l) => l.startsWith('terrace'));
      expect(terraceLine, endsWith('| featured'));
      final aLine = prompt.split('\n').firstWhere((l) => l.startsWith('a |'));
      expect(aLine, endsWith('| regular'));
    });

    test('the schema is {"reasons": [{id: enum of the stop ids, reason}]}', () {
      final json = reasonsSchema(['a', 'b']).toJson();
      expect(json['type'], 'OBJECT');
      final reasons = (json['properties'] as Map)['reasons'] as Map;
      expect(reasons['type'], 'ARRAY');
      expect(reasons['minItems'], anyOf('2', 2));
      final item = reasons['items'] as Map;
      final id = (item['properties'] as Map)['id'] as Map;
      expect(id['enum'], ['a', 'b']);
      expect(((item['properties'] as Map)['reason'] as Map)['type'], 'STRING');
    });
  });

  group('stored in Stop.reason, never in Stop.note', () {
    const base = Stop(
      id: '',
      dayIndex: 0,
      order: 1,
      placeId: 'p',
      placeName: 'P',
      startTime: '09:00',
      durationMin: 45,
      isFeatured: true,
      note: 'Featured',
    );

    test('attachReason sets Stop.reason and leaves the note alone', () {
      final s = attachReason(base, 'Great for temple lovers.');
      expect(s.reason, 'Great for temple lovers.');
      expect(s.note, 'Featured');
    });

    test('a stop with no note gets a reason and still has no note', () {
      final s = attachReason(
        const Stop(id: '', dayIndex: 0, order: 0, placeId: 'p', placeName: 'P'),
        'Great.',
      );
      expect(s.reason, 'Great.');
      expect(s.note, isNull);
    });

    test('everything else about the stop is copied', () {
      final s = attachReason(base, 'Great.');
      expect(
        [
          s.id,
          s.dayIndex,
          s.order,
          s.placeId,
          s.placeName,
          s.startTime,
          s.durationMin,
          s.walkMinFromPrev,
          s.proposedBy,
          s.isFeatured,
          s.boostCount,
          s.vetoCount,
        ],
        [
          base.id,
          base.dayIndex,
          base.order,
          base.placeId,
          base.placeName,
          base.startTime,
          base.durationMin,
          base.walkMinFromPrev,
          base.proposedBy,
          base.isFeatured,
          base.boostCount,
          base.vetoCount,
        ],
      );
    });
  });

  group('validateReasons', () {
    test('accepts a complete reply', () {
      expect(
        validateReasons(reasonsJson({'a': 'One.', 'b': 'Two.'}), ['a', 'b']),
        {'a': 'One.', 'b': 'Two.'},
      );
    });

    test('accepts a bare list as well as an object', () {
      expect(validateReasons('[{"id":"a","reason":"One."}]', ['a']), {
        'a': 'One.',
      });
    });

    test('throws ReasonsRejected, with a kind, for each problem', () {
      void kind(String reply, String k) {
        expect(
          () => validateReasons(reply, ['a', 'b']),
          throwsA(isA<ReasonsRejected>().having((e) => e.kind, 'kind', k)),
        );
      }

      kind('nope', 'unparseable');
      kind(reasonsJson({'a': 'x', 'z': 'y'}), 'unknown id');
      kind(
        '{"reasons":[{"id":"a","reason":"x"},{"id":"a","reason":"y"}]}',
        'duplicate',
      );
      kind(reasonsJson({'a': '', 'b': 'y'}), 'empty reason');
      kind(reasonsJson({'a': 'x' * 141, 'b': 'y'}), 'too long');
      kind(reasonsJson({'a': 'x'}), 'missing stop');
    });
  });

  group('the planner tester tile report', () {
    test('lists the reasons when there are some', () {
      final text = describePlan(
        PlanDebug(
          scheduled: [_stop('a'), _stop('b')],
          stops: const [
            Stop(
              id: '',
              dayIndex: 0,
              order: 0,
              placeId: 'a',
              placeName: 'A',
              startTime: '09:00',
              note: 'Because A.',
            ),
            Stop(
              id: '',
              dayIndex: 0,
              order: 1,
              placeId: 'b',
              placeName: 'B',
              startTime: '10:30',
              note: 'Because B.\nTaxi recommended (~3.0 km)',
            ),
          ],
          reasons: const {'a': 'Because A.', 'b': 'Because B.'},
        ),
      );
      expect(text, contains('AI reasons: 2 of 2 stops'));
      expect(text, contains('Name a: Because A.'));
      expect(text, contains('Name b: Because B.'));
    });

    test('says why there are none', () {
      final text = describePlan(
        PlanDebug(
          scheduled: [_stop('a')],
          stops: const [
            Stop(
              id: '',
              dayIndex: 0,
              order: 0,
              placeId: 'a',
              placeName: 'A',
              startTime: '09:00',
            ),
          ],
          reasonsFailure: 'timeout (no reply within 6s)',
        ),
      );
      expect(text, contains('AI reasons: none (timeout (no reply within 6s))'));
    });
  });

  group('the stub path', () {
    test('is unaffected: the stub planner is built and its notes have no reason line', () async {
      final planner = buildPlannerService(
        repo,
        gemini: GeminiClient(),
        osrm: OsrmService(),
        stub: true,
      );
      expect(planner, isA<StubPlannerService>());
      final stops = await planner.generatePlan(request());
      expect(
        stops.every((s) => s.note == null || !s.note!.contains('\n')),
        isTrue,
      );
    });

    test('the AI planner is built with a reasoner', () {
      final planner = buildPlannerService(
        repo,
        gemini: GeminiClient(),
        osrm: OsrmService(),
        stub: false,
      );
      expect(planner, isA<GeminiPlannerService>());
      expect((planner as GeminiPlannerService).reasoner, isNotNull);
    });
  });
}

ScheduledStop _stop(String id) => ScheduledStop(
  place: sight(id),
  arriveMin: 540,
  startMin: 540,
  leaveMin: 600,
  travelMinFromPrev: 0,
);
