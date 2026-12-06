import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/features/planner/candidates.dart';
import 'package:egyptory/features/planner/taste_picker.dart';
import 'package:firebase_ai/firebase_ai.dart' show Schema;
import 'package:flutter_test/flutter_test.dart';

Candidate cand(String id, double score, {PlaceType type = PlaceType.monument, List<String> tags = const ['temples'], bool outdoor = true}) =>
    Candidate(
      Place(
        id: id,
        cityId: 'luxor',
        nameEn: 'Name of $id',
        nameAr: id,
        location: const GeoPoint(25, 32),
        type: type,
        tags: tags,
        eras: const ['pharaonic'],
        avgVisitMin: 90,
        outdoor: outdoor,
      ),
      score,
    );

/// Six sights (a..f, scores 6..1) and three meal places (m1..m3, scores 0.9..0.7).
List<Candidate> pool() => [
      cand('a', 6),
      cand('b', 5),
      cand('c', 4),
      cand('d', 3),
      cand('e', 2),
      cand('f', 1),
      cand('m1', 0.9, type: PlaceType.restaurant, tags: ['street-food'], outdoor: false),
      cand('m2', 0.8, type: PlaceType.cafe, tags: ['street-food'], outdoor: false),
      cand('m3', 0.7, type: PlaceType.restaurant, tags: ['lunch'], outdoor: false),
    ];

PickRequest request({List<Candidate>? candidates, Pace pace = Pace.medium, int? count}) => PickRequest(
      candidates: candidates ?? pool(),
      mergedTastes: const ['temples', 'street-food'],
      conflicts: const ['1 of 2 picked Museums'],
      pace: pace,
      count: count,
    );

GeminiTastePicker gemini(GeminiCall call, {Duration timeout = const Duration(seconds: 2), TastePicker? fallback}) =>
    GeminiTastePicker(call: call, timeout: timeout, fallback: fallback);

Future<String> Function(String, Schema) reply(String text) => (_, _) async => text;

void main() {
  group('PickRequest', () {
    test('count defaults to the pace cap', () {
      expect(PickRequest(candidates: pool(), pace: Pace.slow).count, 4);
      expect(PickRequest(candidates: pool(), pace: Pace.medium).count, 5);
      expect(PickRequest(candidates: pool(), pace: Pace.fast).count, 6);
    });

    test('the target is limited by the number of candidates', () {
      expect(request(candidates: [cand('a', 1), cand('b', 1)]).target, 2);
      expect(request().target, 5);
    });
  });

  group('CodeTastePicker', () {
    final code = CodeTastePicker();

    test('takes the best scores, in priority order, up to count', () async {
      final r = await code.pickWithSource(request(count: 4, candidates: [for (final c in pool()) if (!c.isMeal) c]));
      expect(r.ids, ['a', 'b', 'c', 'd']);
      expect(r.source, PickSource.code);
    });

    test('never more than 2 restaurants or cafes', () async {
      final candidates = [for (var i = 0; i < 5; i++) cand('m$i', 10.0 - i, type: PlaceType.restaurant), cand('s1', 1), cand('s2', 0.5)];
      final ids = await code.pick(request(candidates: candidates, count: 5));
      expect(ids.where((i) => i.startsWith('m')), hasLength(2));
      expect(ids, hasLength(4)); // 2 meals + 2 sights: nothing else to choose
    });

    test('respects count', () async {
      for (final n in [1, 3, 4, 5, 6]) {
        expect((await code.pick(request(count: n))).length, lessThanOrEqualTo(n));
      }
      expect(await code.pick(request(count: 0)), isEmpty);
    });

    test('guarantees one meal place when count is 4 or more', () async {
      // Six sights outscore every meal place, but a day of 4+ needs a meal.
      final ids = await code.pick(request(count: 4));
      expect(ids, hasLength(4));
      expect(ids.where((i) => i.startsWith('m')), ['m1']);
      expect(ids, containsAll(['a', 'b', 'c']));
    });

    test('does not force a meal when the day is shorter than 4', () async {
      final ids = await code.pick(request(count: 3));
      expect(ids, ['a', 'b', 'c']);
    });

    test('keeps a meal that already scores high in its priority place', () async {
      final candidates = [cand('m1', 9, type: PlaceType.restaurant), cand('a', 5), cand('b', 4), cand('c', 3), cand('d', 2)];
      expect(await code.pick(request(candidates: candidates, count: 4)), ['m1', 'a', 'b', 'c']);
    });

    test('is deterministic and breaks ties by id', () async {
      final tied = [cand('c', 1), cand('a', 1), cand('b', 1)];
      expect(await code.pick(request(candidates: tied, count: 2)), ['a', 'b']);
      expect(await code.pick(request(candidates: tied.reversed.toList(), count: 2)), ['a', 'b']);
    });

    test('no candidates gives nothing', () async {
      expect(await code.pick(request(candidates: const [])), isEmpty);
    });
  });

  group('GeminiTastePicker accepts', () {
    test('a valid reply', () async {
      final r = await gemini(reply('{"ids":["a","c","m1","b","d"]}')).pickWithSource(request());
      expect(r.source, PickSource.gemini);
      expect(r.ids, ['a', 'c', 'm1', 'b', 'd']);
    });

    test('a bare array', () async {
      final r = await gemini(reply('["a","b","c","d","e"]')).pickWithSource(request());
      expect(r.source, PickSource.gemini);
    });

    test('one fewer than count', () async {
      final r = await gemini(reply('{"ids":["a","b","c","d"]}')).pickWithSource(request());
      expect(r.source, PickSource.gemini);
      expect(r.ids, ['a', 'b', 'c', 'd']);
    });

    test('fewer candidates than the pace allows', () async {
      final two = [cand('a', 2), cand('b', 1)];
      final r = await gemini(reply('{"ids":["b","a"]}')).pickWithSource(request(candidates: two));
      expect(r.source, PickSource.gemini);
      expect(r.ids, ['b', 'a']);
    });
  });

  group('GeminiTastePicker falls back to the code picker', () {
    Future<void> check(String name, GeminiCall call, {Duration timeout = const Duration(seconds: 2)}) async {
      final expected = await CodeTastePicker().pick(request());
      final r = await gemini(call, timeout: timeout).pickWithSource(request());
      expect(r.source, PickSource.code, reason: name);
      expect(r.ids, expected, reason: name);
    }

    test('an id that is not a candidate', () => check('unknown', reply('{"ids":["a","b","c","d","zzz"]}')));
    test('a duplicate id', () => check('duplicate', reply('{"ids":["a","a","b","c","d"]}')));
    test('too many ids', () => check('too many', reply('{"ids":["a","b","c","d","e","f"]}')));
    test('too few ids', () => check('too few', reply('{"ids":["a","b","c"]}')));
    test('no ids', () => check('empty', reply('{"ids":[]}')));
    test('bad JSON', () => check('bad json', reply('here you go: a, b, c')));
    test('JSON without ids', () => check('no ids key', reply('{"places":["a"]}')));
    test('ids that are not strings', () => check('numbers', reply('{"ids":[1,2,3,4,5]}')));
    test('an empty reply', () => check('empty string', reply('')));
    test('a timeout', () => check('timeout', (_, _) => Completer<String>().future, timeout: const Duration(milliseconds: 20)));
    test('an async error', () => check('async error', (_, _) async => throw Exception('quota exceeded')));
    test('a synchronous error', () => check('sync error', (_, _) => throw StateError('no model')));

    test('and never throws even if the fallback fails too', () async {
      final picker = gemini(reply('nonsense'), fallback: _Throwing());
      final r = await picker.pickWithSource(request());
      expect(r.ids, isEmpty);
      expect(await picker.pick(request()), isEmpty);
    });

    test('and does not call Gemini when there is nothing to choose from', () async {
      var called = false;
      final r = await gemini((_, _) async {
        called = true;
        return '{"ids":[]}';
      }).pickWithSource(request(candidates: const []));
      expect(called, isFalse);
      expect(r.ids, isEmpty);
    });
  });

  group('prompt and schema', () {
    test('the prompt lists every candidate id and the tastes, conflicts and count', () async {
      String? seen;
      await gemini((prompt, _) async {
        seen = prompt;
        return '{"ids":["a","b","c","d","e"]}';
      }).pick(request());
      for (final c in pool()) {
        expect(seen, contains(c.place.id));
      }
      expect(seen, contains('temples, street-food'));
      expect(seen, contains('1 of 2 picked Museums'));
      expect(seen, contains('exactly 5 ids'));
      expect(seen, contains('at most 2 restaurants or cafes'));
    });

    test('each candidate is one line: id | name | type | tags | era | minutes | outdoor', () {
      final prompt = buildPickPrompt(request());
      expect(prompt, contains('a | Name of a | monument | temples | pharaonic | 90 min | outdoor'));
      expect(prompt, contains('m1 | Name of m1 | restaurant | street-food | pharaonic | 90 min | indoor'));
    });

    test('the schema restricts the ids to the candidates', () async {
      Schema? schema;
      await gemini((_, s) async {
        schema = s;
        return '{"ids":["a","b","c","d","e"]}';
      }).pick(request());
      final props = schema!.toJson()['properties'] as Map;
      final ids = props['ids'] as Map;
      expect(ids['type'], 'ARRAY');
      expect((ids['items'] as Map)['enum'], [for (final c in pool()) c.place.id]);
      expect(ids['maxItems'], 5);
      expect(ids['minItems'], 4);
    });

    test('with fewer candidates than the pace allows, the count in the prompt is the target', () {
      expect(buildPickPrompt(request(candidates: [cand('a', 1), cand('b', 1)])), contains('exactly 2 ids'));
    });

    test('no tastes are described as none given', () {
      final r = PickRequest(candidates: pool(), pace: Pace.medium);
      expect(buildPickPrompt(r), contains('none given'));
      expect(buildPickPrompt(r), isNot(contains('disagrees')));
    });
  });

  group('FallbackTastePicker', () {
    test('reports gemini when the primary answers', () async {
      final picker = FallbackTastePicker(gemini(reply('{"ids":["a","b","c","d","e"]}')), CodeTastePicker());
      final r = await picker.pickWithSource(request());
      expect(r.source, PickSource.gemini);
      expect(picker.lastSource, PickSource.gemini);
    });

    test('reports code when Gemini gave an invalid reply', () async {
      final picker = FallbackTastePicker(gemini(reply('{"ids":["nope"]}')), CodeTastePicker());
      final r = await picker.pickWithSource(request());
      expect(r.source, PickSource.code);
      expect(picker.lastSource, PickSource.code);
      expect(r.ids, await CodeTastePicker().pick(request()));
    });

    test('uses the fallback when the primary throws', () async {
      final picker = FallbackTastePicker(_Throwing(), CodeTastePicker());
      final r = await picker.pickWithSource(request());
      expect(r.source, PickSource.code);
      expect(r.ids, isNotEmpty);
      expect(await picker.pick(request()), r.ids);
    });

    test('returns nothing, without throwing, if both throw', () async {
      final picker = FallbackTastePicker(_Throwing(), _Throwing());
      expect(await picker.pick(request()), isEmpty);
      expect(picker.lastSource, PickSource.code);
    });

    test('lastSource is null before the first pick and follows the latest one', () async {
      var good = true;
      final picker = FallbackTastePicker(
        gemini((_, _) async => good ? '{"ids":["a","b","c","d","e"]}' : 'garbage'),
        CodeTastePicker(),
      );
      expect(picker.lastSource, isNull);
      await picker.pick(request());
      expect(picker.lastSource, PickSource.gemini);
      good = false;
      await picker.pick(request());
      expect(picker.lastSource, PickSource.code);
    });
  });
}

class _Throwing extends TastePicker {
  @override
  Future<PickResult> pickWithSource(PickRequest request) => throw StateError('boom');
}
