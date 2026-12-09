import 'dart:async';
import 'dart:typed_data';

import 'package:egyptory/core/config/app_config.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/firestore/firestore_paths.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/services/gemini_client.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/matching/gemini_matching_service.dart';
import 'package:egyptory/features/matching/matching_service.dart';
import 'package:egyptory/features/snap/gemini_snap_service.dart' show AiUsageCounter;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_ai/firebase_ai.dart' show Schema;
import 'package:flutter_test/flutter_test.dart';

// ---- data -------------------------------------------------------------------

const me = AppUser(uid: 'me-uid-123', displayName: 'Secret Traveler', email: 'secret@example.com', languages: ['en']);
const tastes = ['street-food', 'fatimid', 'slow-pace'];

Trip plan(String id, {List<String> mergedTastes = const [], Pace pace = Pace.medium, int members = 1}) => Trip(
  id: id,
  cityId: 'cairo',
  title: 'Private title $id',
  startDate: DateTime(2026, 12, 20),
  organizerId: 'organizer-uid-$id',
  memberIds: [for (var i = 0; i < members; i++) 'member-$id-$i'],
  mergedTastes: mergedTastes,
  pace: pace,
);

/// p1: food and Fatimid (stub 2/3), p2: museums (stub 0), p3: slow pace (stub 1/3).
final plans = [
  plan('p1', mergedTastes: ['street-food', 'fatimid']),
  plan('p2', mergedTastes: ['museums'], pace: Pace.fast),
  plan('p3', mergedTastes: ['slow-pace'], pace: Pace.slow, members: 2),
];

Future<List<PlanFacts>> fakeFacts(List<Trip> trips) async => [
  for (final t in trips) PlanFacts.fromTrip(t, city: 'Cairo', placeNames: ['Place of ${t.id}'], placeTags: ['bazaars']),
];

Map<String, dynamic> row(String id, num score, String reason) => {'id': id, 'score': score, 'reason': reason};

// ---- fakes ------------------------------------------------------------------

class FakeGemini extends GeminiClient {
  Future<Map<String, dynamic>> Function(String prompt) onJson = (_) async => {'matches': []};
  int calls = 0;
  final prompts = <String>[];
  final schemas = <Schema>[];

  @override
  Future<Map<String, dynamic>> json(
    String prompt, {
    required Schema schema,
    String? system,
    double temperature = 0.2,
    List<({Uint8List bytes, String mimeType})> images = const [],
  }) {
    calls++;
    prompts.add('${system ?? ''}\n$prompt');
    schemas.add(schema);
    return onJson(prompt);
  }

  @override
  Future<String> text(String prompt, {String? system, double temperature = AppConfig.narrationTemperature}) =>
      throw UnimplementedError('matching only uses json()');
}

class Harness {
  Harness({String? uid = 'u1', Duration timeout = const Duration(seconds: 8)}) {
    service = GeminiMatchingService(
      gemini: gemini,
      facts: (t) {
        factLoads++;
        return fakeFacts(t);
      },
      usage: AiUsageCounter(db: db, uid: () => uid, now: () => today),
      timeout: timeout,
    );
  }

  static final today = DateTime(2026, 12, 8);
  final db = Db(FakeFirebaseFirestore());
  final gemini = FakeGemini();
  late final GeminiMatchingService service;
  int factLoads = 0;

  Future<List<MatchResult<Trip>>> rank([List<String> t = tastes, List<Trip>? p]) => service.rankPlans(me: me, myTastes: t, plans: p ?? plans);

  Future<int> usageCount() async => ((await db.aiUsage.doc(DocIds.aiUsage('u1', today)).get()).data()?['count'] as num?)?.toInt() ?? 0;
}

List<String> ids(List<MatchResult<Trip>> r) => [for (final m in r) m.item.id];

void main() {
  group('GeminiMatchingService', () {
    test('valid output: Gemini scores and reasons, best first, one usage', () async {
      final h = Harness();
      h.gemini.onJson = (_) async => {
        'matches': [
          row('p1', 0.92, 'You both picked street food and Fatimid history.'),
          row('p2', 0.15, 'A fast museum day, far from your tastes.'),
          row('p3', 0.6, 'A slow pace like yours.'),
        ],
      };
      final r = await h.rank();
      expect(ids(r), ['p1', 'p3', 'p2']);
      expect(r.first.score, 0.92);
      expect(r.first.reason, 'You both picked street food and Fatimid history.');
      expect(h.service.lastSource, MatchSource.ai);
      expect(h.gemini.calls, 1);
      expect(await h.usageCount(), 1);
    });

    test('the prompt has facts only: no names, emails, user ids or titles', () async {
      final h = Harness();
      await h.rank();
      final sent = h.gemini.prompts.single;
      for (final secret in ['Secret Traveler', 'secret@example.com', 'me-uid-123', 'organizer-uid', 'member-', 'Private title']) {
        expect(sent, isNot(contains(secret)), reason: secret);
      }
      // ...but it does have what the model needs to judge taste fit.
      expect(sent, contains('Street food, Fatimid Cairo, Slow pace'));
      expect(sent, contains('id: p1; city: Cairo; places: Place of p1; themes: Street food, Fatimid Cairo, Bazaars; pace: medium'));
      expect(sent, contains('group: 2 joined, no limit'));
      expect(sent, contains('Language: English'));
    });

    test('the plan ids are an enum in the schema', () async {
      final h = Harness();
      await h.rank();
      final json = h.gemini.schemas.single.toJson().toString();
      expect(json, contains('enum'));
      for (final id in ['p1', 'p2', 'p3']) {
        expect(json, contains(id));
      }
    });

    test('unknown and duplicate ids are dropped', () async {
      final h = Harness();
      h.gemini.onJson = (_) async => {
        'matches': [
          row('made-up', 1, 'Invented plan.'),
          row('p2', 0.9, 'First answer for p2.'),
          row('p2', 0.1, 'Duplicate answer for p2.'),
          {'id': 'p3', 'score': 'high', 'reason': 'Score is not a number.'},
          'not a map',
        ],
      };
      final r = await h.rank();
      expect(ids(r), ['p2', 'p1', 'p3']);
      expect(r.first.reason, 'First answer for p2.');
      expect(r.first.score, 0.9);
      // p3's row had no number score: it keeps the stub's score and no reason.
      final p3 = r.firstWhere((m) => m.item.id == 'p3');
      expect(p3.score, closeTo(1 / 3, 1e-9));
      expect(p3.reason, isEmpty);
    });

    test('plans Gemini missed keep the stub score and an empty reason', () async {
      final h = Harness();
      h.gemini.onJson = (_) async => {
        'matches': [row('p2', 0.95, 'Picked by the model.')],
      };
      final r = await h.rank();
      expect(ids(r), ['p2', 'p1', 'p3']);
      final p1 = r[1];
      expect(p1.score, closeTo(2 / 3, 1e-9));
      expect(p1.reason, isEmpty);
    });

    test('scores are clamped to 0..1', () async {
      final h = Harness();
      h.gemini.onJson = (_) async => {
        'matches': [row('p1', 1.7, 'Too high.'), row('p2', -0.4, 'Too low.'), row('p3', 0.5, 'Fine.')],
      };
      final r = await h.rank();
      expect({for (final m in r) m.item.id: m.score}, {'p1': 1.0, 'p3': 0.5, 'p2': 0.0});
    });

    test('a multi-sentence reason is trimmed to the first sentence', () async {
      final h = Harness();
      h.gemini.onJson = (_) async => {
        'matches': [row('p1', 0.8, '  You both love\nstreet food.   Also, the guide is famous! Book now.')],
      };
      final r = await h.rank();
      expect(r.first.reason, 'You both love street food.');
      expect(GeminiMatchingService.firstSentence('تحبان الطعام الشعبي. وأيضا البازارات.'), 'تحبان الطعام الشعبي.');
      expect(GeminiMatchingService.firstSentence('No full stop at all'), 'No full stop at all');
    });

    test('timeout: stub results, never throws', () async {
      final h = Harness(timeout: const Duration(milliseconds: 50));
      h.gemini.onJson = (_) => Completer<Map<String, dynamic>>().future; // never answers
      final r = await h.rank();
      expect(ids(r), ['p1', 'p3', 'p2']);
      expect(r.every((m) => m.reason.isEmpty), isTrue);
      expect(r.first.score, closeTo(2 / 3, 1e-9));
      expect(h.service.lastSource, MatchSource.timeout);
    });

    test('bad JSON: stub results, never throws', () async {
      final h = Harness();
      h.gemini.onJson = (_) async => throw const FormatException('Unexpected character');
      var r = await h.rank();
      expect(ids(r), ['p1', 'p3', 'p2']);
      expect(h.service.lastSource, MatchSource.error);

      h.gemini.onJson = (_) async => {'matches': 'not a list'};
      r = await h.rank(['street-food']);
      expect(r.every((m) => m.reason.isEmpty), isTrue);
      expect(h.service.lastSource, MatchSource.error);
    });

    test('a failing fact loader: stub results, never throws', () async {
      final db = Db(FakeFirebaseFirestore());
      final s = GeminiMatchingService(
        gemini: FakeGemini(),
        facts: (_) async => throw StateError('offline'),
        usage: AiUsageCounter(db: db, uid: () => 'u1'),
      );
      final r = await s.rankPlans(me: me, myTastes: tastes, plans: plans);
      expect(ids(r), ['p1', 'p3', 'p2']);
      expect(s.lastSource, MatchSource.error);
    });

    test('usage limit: stub results and no Gemini call', () async {
      final h = Harness();
      await h.db.aiUsage.doc(DocIds.aiUsage('u1', Harness.today)).set({'count': AppConfig.dailySnapLimit});
      final r = await h.rank();
      expect(ids(r), ['p1', 'p3', 'p2']);
      expect(h.gemini.calls, 0);
      expect(h.service.lastSource, MatchSource.limit);
      expect(await h.usageCount(), AppConfig.dailySnapLimit);
    });

    test('signed out counts as the limit: no call', () async {
      final h = Harness(uid: null);
      await h.rank();
      expect(h.gemini.calls, 0);
      expect(h.service.lastSource, MatchSource.limit);
    });

    test('cache hit: same tastes and plans make no second call and use no allowance', () async {
      final h = Harness();
      h.gemini.onJson = (_) async => {
        'matches': [row('p1', 0.9, 'Cached reason.'), row('p2', 0.2, 'Low.'), row('p3', 0.5, 'Mid.')],
      };
      await h.rank();
      final again = await h.rank(['slow-pace', 'fatimid', 'street-food']); // same tastes, other order
      expect(h.gemini.calls, 1);
      expect(await h.usageCount(), 1);
      expect(h.service.lastSource, MatchSource.cache);
      expect(again.first.reason, 'Cached reason.');

      // Join a trip re-scores one plan after the traveler picks tastes: cached too.
      final single = await h.rank(tastes, [plans[2]]);
      expect(h.gemini.calls, 1);
      expect(single.single.reason, 'Mid.');
    });

    test('re-ranking the list and re-scoring one plan at once: one call, the same reason', () async {
      final h = Harness();
      final answer = Completer<Map<String, dynamic>>();
      h.gemini.onJson = (_) => answer.future;
      // Join a trip after the traveler picks tastes in Request to join.
      final list = h.rank();
      final single = h.rank(tastes, [plans[0]]);
      await Future<void>.delayed(Duration.zero);
      answer.complete({
        'matches': [row('p1', 0.9, 'You both picked street food.'), row('p2', 0.1, 'Low.'), row('p3', 0.4, 'Mid.')],
      });
      expect((await single).single.reason, 'You both picked street food.');
      expect((await list).first.reason, 'You both picked street food.');
      expect(h.gemini.calls, 1);
      expect(await h.usageCount(), 1);
    });

    test('a failed call releases a waiting call with stub results', () async {
      final h = Harness();
      final answer = Completer<Map<String, dynamic>>();
      h.gemini.onJson = (_) => answer.future;
      final list = h.rank();
      final single = h.rank(tastes, [plans[0]]);
      await Future<void>.delayed(Duration.zero);
      answer.completeError(const FormatException('bad'));
      expect((await single).single.reason, isEmpty);
      expect((await list).every((m) => m.reason.isEmpty), isTrue);
      expect(h.gemini.calls, 1);
    });

    test('the cache misses when tastes or a plan change', () async {
      final h = Harness();
      h.gemini.onJson = (prompt) async => {
        'matches': [
          for (final id in ['p1', 'p2', 'p3'])
            if (prompt.contains('id: $id;')) row(id, 0.5, 'Fits.'),
        ],
      };
      await h.rank();
      await h.rank(['museums']);
      expect(h.gemini.calls, 2);
      await h.rank(tastes, [
        plans[0],
        plans[1],
        plan('p3', mergedTastes: ['slow-pace'], pace: Pace.fast),
      ]);
      expect(h.gemini.calls, 3);
      // Only the changed plan is sent.
      expect(h.gemini.prompts.last, contains('id: p3'));
      expect(h.gemini.prompts.last, isNot(contains('id: p1')));
    });

    test('no tastes or no plans: stub, no call, no allowance', () async {
      final h = Harness();
      final r = await h.rank(const []);
      expect(r.every((m) => m.score == 0 && m.reason.isEmpty), isTrue);
      expect(await h.rank(tastes, const []), isEmpty);
      expect(h.gemini.calls, 0);
      expect(h.factLoads, 0);
      expect(h.service.lastSource, MatchSource.skipped);
    });

    test('Arabic reasons are asked for in Arabic', () async {
      final db = Db(FakeFirebaseFirestore());
      final gemini = FakeGemini();
      final s = GeminiMatchingService(
        gemini: gemini,
        facts: fakeFacts,
        usage: AiUsageCounter(db: db, uid: () => 'u1'),
        lang: 'ar',
      );
      await s.rankPlans(me: me, myTastes: tastes, plans: plans);
      expect(gemini.prompts.single, contains('Language: Arabic'));
    });

    test('rankTravelers stays the stub', () async {
      final h = Harness();
      final r = await h.service.rankTravelers(
        trip: plans.first,
        travelers: const [PublicProfile(uid: 'x', displayName: 'X')],
      );
      expect(r.single.score, 0);
      expect(h.gemini.calls, 0);
    });
  });

  group('firestorePlanFacts', () {
    test('reads stops in day and order, place tags and the city name', () async {
      final db = Db(FakeFirebaseFirestore());
      await db.raw.doc('cities/cairo').set({'nameEn': 'Cairo', 'nameAr': 'القاهرة'});
      await db.raw.doc('places/cairo-al-azhar').set({
        'cityId': 'cairo',
        'nameEn': 'Al-Azhar Mosque',
        'tags': ['islamic-history', 'architecture'],
      });
      await db.raw.doc('places/cairo-khan-el-khalili').set({
        'cityId': 'cairo',
        'nameEn': 'Khan el-Khalili',
        'tags': ['bazaars'],
      });
      final t = plan('trip1', mergedTastes: ['street-food']);
      await db
          .stops('trip1')
          .doc('b')
          .set(const Stop(id: 'b', dayIndex: 1, order: 0, placeId: 'cairo-khan-el-khalili', placeName: 'Khan el-Khalili'));
      await db.stops('trip1').doc('a').set(const Stop(id: 'a', dayIndex: 0, order: 0, placeId: 'cairo-al-azhar', placeName: 'Al-Azhar Mosque'));

      final facts = (await firestorePlanFacts(db, PlacesRepository(db))([t])).single;
      expect(facts.city, 'Cairo');
      expect(facts.placeNames, ['Al-Azhar Mosque', 'Khan el-Khalili']);
      expect(facts.themeTags, ['Street food', 'Islamic history', 'Architecture', 'Bazaars']);
      expect(facts.line, isNot(contains('Private title')));
    });
  });

  test('buildMatchingService: STUB_MATCHING keeps the stub', () {
    final db = Db(FakeFirebaseFirestore());
    final places = PlacesRepository(db);
    expect(buildMatchingService(gemini: FakeGemini(), db: db, places: places, uid: () => 'u1', stub: true), isA<StubMatchingService>());
    expect(buildMatchingService(gemini: FakeGemini(), db: db, places: places, uid: () => 'u1', stub: false), isA<GeminiMatchingService>());
  });
}
