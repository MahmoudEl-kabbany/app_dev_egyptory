import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

import '../../core/firestore/db.dart';
import '../../core/models/models.dart';
import '../../core/services/gemini_client.dart';
import '../explore/data/places_repository.dart';
import '../snap/gemini_snap_service.dart' show AiUsageCounter, factsHash;
import '../trips/logic/taste_catalog.dart';
import 'matching_service.dart';

/// Keep the offline stub (tag overlap, no reason, no AI):
/// `flutter run --dart-define=STUB_MATCHING=true`.
const bool useStubMatching = bool.fromEnvironment('STUB_MATCHING');

/// What the model is told about one plan. Facts only, all from our data:
/// never a title, a name, an email or a user id.
@immutable
class PlanFacts {
  const PlanFacts({
    required this.id,
    required this.city,
    required this.placeNames,
    required this.themeTags,
    required this.pace,
    required this.members,
    this.maxMembers,
  });

  /// From the trip alone, when its stops and places can't be read.
  factory PlanFacts.fromTrip(Trip t, {String? city, List<String> placeNames = const [], Iterable<String> placeTags = const []}) => PlanFacts(
    id: t.id,
    city: city ?? t.cityId,
    placeNames: placeNames,
    themeTags: {
      for (final tag in [...t.mergedTastes, ...placeTags]) tagLabel(tag),
    }.toList(),
    pace: t.pace.name,
    members: t.memberIds.length,
    maxMembers: t.joinLimits.maxMembers,
  );

  final String id;
  final String city;
  final List<String> placeNames;
  final List<String> themeTags;
  final String pace;
  final int members;
  final int? maxMembers;

  String get groupSize => maxMembers == null ? '$members joined, no limit' : '$members of $maxMembers joined';

  /// One prompt line. Also the plan's fingerprint in the cache key, so any
  /// change to what the model sees (stops, tastes, pace, size) re-ranks it.
  String get line =>
      '- id: $id; city: $city; places: ${placeNames.isEmpty ? 'not planned yet' : placeNames.join(', ')}; '
      'themes: ${themeTags.isEmpty ? 'none' : themeTags.join(', ')}; pace: $pace; group: $groupSize';
}

/// A taste id as words: "street-food" -> "Street food", "west-bank" -> "west bank".
String tagLabel(String id) {
  final label = TasteCatalog.label(id);
  return label == id ? id.replaceAll('-', ' ') : label;
}

/// Reads what [PlanFacts] needs for each plan: its stops (place names, in
/// order), the places' tags and the city name.
typedef PlanFactsLoader = Future<List<PlanFacts>> Function(List<Trip> plans);

/// The production loader: stops from Firestore, places and cities from the
/// (cached) [PlacesRepository]. A plan whose stops can't be read is described
/// from the trip alone.
PlanFactsLoader firestorePlanFacts(Db db, PlacesRepository places) => (plans) async {
  final all = await places.getAllPlaces().catchError((Object _) => <Place>[]);
  final cities = await places.getCities().catchError((Object _) => <City>[]);
  final placeById = {for (final p in all) p.id: p};
  final cityName = {for (final c in cities) c.id: c.nameEn};
  return Future.wait([
    for (final t in plans)
      db
          .stops(t.id)
          .get()
          .then((q) {
            final stops = q.docs.map((d) => d.data()).toList()
              ..sort((a, b) => a.dayIndex != b.dayIndex ? a.dayIndex.compareTo(b.dayIndex) : a.order.compareTo(b.order));
            return PlanFacts.fromTrip(
              t,
              city: cityName[t.cityId],
              placeNames: [for (final s in stops) s.placeName],
              placeTags: [for (final s in stops) ...?placeById[s.placeId]?.tags],
            );
          })
          .catchError((Object _) => PlanFacts.fromTrip(t, city: cityName[t.cityId])),
  ]);
};

/// How the last [GeminiMatchingService.rankPlans] call was answered (for the
/// developer tile and the tests).
enum MatchSource {
  /// Gemini ranked at least one plan.
  ai,

  /// Every plan came from the cache: no call.
  cache,

  /// Nothing to rank with: no tastes or no plans. No call.
  skipped,

  /// The daily AI limit was reached: stub scores.
  limit,

  /// Gemini took longer than the timeout: stub scores.
  timeout,

  /// Gemini or the loader failed, or the JSON was bad: stub scores.
  error,
}

/// The real [MatchingService.rankPlans]: code has already applied the hard
/// rules; Gemini only judges taste fit and writes a one-sentence reason from
/// the facts it was given. Plans it misses keep the stub's score. Any failure
/// falls back to the stub; nothing is ever thrown to the UI.
///
/// [rankTravelers] is still the stub (not used by any screen yet).
class GeminiMatchingService implements MatchingService {
  GeminiMatchingService({
    required this._gemini,
    required this._facts,
    required this.usage,
    this.lang = 'en',
    this.timeout = const Duration(seconds: 8),
    this.cacheSize = 200,
    MatchingService? fallback,
  }) : _fallback = fallback ?? StubMatchingService();

  /// The app's wiring: Firestore facts and the shared daily AI limit.
  GeminiMatchingService.fromServices({
    required GeminiClient gemini,
    required Db db,
    required PlacesRepository places,
    required String? Function() uid,
    String lang = 'en',
  }) : this(
         gemini: gemini,
         facts: firestorePlanFacts(db, places),
         usage: AiUsageCounter(db: db, uid: uid),
         lang: lang,
       );

  final GeminiClient _gemini;
  final PlanFactsLoader _facts;
  final MatchingService _fallback;

  /// Same daily allowance as Snap and Listen: one take per Gemini call.
  final AiUsageCounter usage;

  /// Language of the reasons: 'en' or 'ar'. The app UI is English.
  final String lang;
  final Duration timeout;
  final int cacheSize;

  /// Per plan: hash(lang, tastes, plan facts) -> (score, reason). Insertion
  /// ordered, so the oldest entry is dropped first.
  final _cache = <String, ({double score, String reason})>{};

  /// Per plan key: the answer of a Gemini call that hasn't returned yet.
  final _inFlight = <String, Completer<({double score, String reason})?>>{};

  /// How the last [rankPlans] call was answered.
  MatchSource? lastSource;

  static const _system =
      'You match a traveler to public trip plans in Egypt by taste. The app has already checked dates, '
      'languages, age, gender and group limits, so judge ONLY how well each plan fits the traveler\'s tastes and pace. '
      'Use only the facts given. Never invent places, people, prices or details.';

  static String prompt({required List<String> tastes, required List<PlanFacts> plans, required String lang}) {
    final b = StringBuffer()
      ..writeln("Traveler's tastes: ${tastes.map(tagLabel).join(', ')}")
      ..writeln('Plans:');
    for (final p in plans) {
      b.writeln(p.line);
    }
    b
      ..writeln('For EVERY plan give:')
      ..writeln('- score: taste fit from 0 (nothing in common) to 1 (a perfect fit).')
      ..writeln(
        '- reason: ONE short sentence, at most 20 words, addressed to the traveler ("you"), '
        'naming the shared tastes or the plan details that fit, e.g. "You both picked street food, Fatimid history and a slow pace." '
        'Use only the tastes and plan details above. No names, no numbers you were not given.',
      )
      ..writeln('Language: ${lang == 'ar' ? 'Arabic' : 'English'}.');
    return b.toString();
  }

  static Schema schema(List<String> planIds) => Schema.object(
    properties: {
      'matches': Schema.array(
        items: Schema.object(
          properties: {
            'id': Schema.enumString(enumValues: planIds),
            'score': Schema.number(),
            'reason': Schema.string(),
          },
        ),
      ),
    },
  );

  /// The first sentence only, whitespace collapsed.
  static String firstSentence(String text) {
    final t = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    final m = RegExp(r'^.*?[.!?؟](?=\s|$)').firstMatch(t);
    return (m?.group(0) ?? t).trim();
  }

  String _key(List<String> tastes, PlanFacts p) => factsHash([
    lang,
    ...([...tastes]..sort()),
    p.line,
  ]);

  @override
  Future<List<MatchResult<Trip>>> rankPlans({required AppUser me, required List<String> myTastes, required List<Trip> plans}) async {
    final stub = await _fallback.rankPlans(me: me, myTastes: myTastes, plans: plans);
    if (myTastes.isEmpty || plans.isEmpty) {
      lastSource = MatchSource.skipped;
      return _sorted(stub);
    }
    try {
      final picked = await _rank(myTastes, plans).timeout(timeout);
      return _sorted([
        for (final s in stub)
          if (picked[s.item.id] case final p?) MatchResult(s.item, p.score, p.reason) else s,
      ]);
    } on TimeoutException {
      lastSource = MatchSource.timeout;
    } on _LimitReached {
      lastSource = MatchSource.limit;
    } catch (e) {
      debugPrint('GeminiMatchingService: $e');
      lastSource = MatchSource.error;
    }
    return _sorted(stub);
  }

  /// Cached results, answers already on their way, plus one Gemini call for
  /// the rest. Join a trip re-ranks the list and re-scores one plan at the same
  /// moment; the second call waits for the first instead of asking again, so
  /// both show the same reason and only one call is counted.
  Future<Map<String, ({double score, String reason})>> _rank(List<String> tastes, List<Trip> plans) async {
    final facts = await _facts(plans);
    final out = <String, ({double score, String reason})>{};
    final waiting = <String, Future<({double score, String reason})?>>{};
    final todo = <PlanFacts>[];
    for (final f in facts) {
      final key = _key(tastes, f);
      final hit = _cache[key];
      final pending = _inFlight[key];
      if (hit != null) {
        out[f.id] = hit;
      } else if (pending != null) {
        waiting[f.id] = pending.future;
      } else if (!todo.any((t) => t.id == f.id)) {
        todo.add(f);
      }
    }
    if (todo.isNotEmpty) await _ask(tastes, todo, out);
    for (final e in waiting.entries) {
      final r = await e.value;
      if (r != null) out[e.key] = r;
    }
    if (todo.isEmpty) lastSource = MatchSource.cache;
    return out;
  }

  /// One Gemini call for [todo]; fills [out] and the cache. Whatever happens,
  /// every waiting call is released (with null for a plan with no answer).
  Future<void> _ask(List<String> tastes, List<PlanFacts> todo, Map<String, ({double score, String reason})> out) async {
    final keys = {for (final f in todo) f.id: _key(tastes, f)};
    final mine = {for (final k in keys.values) k: Completer<({double score, String reason})?>()};
    _inFlight.addAll(mine);
    try {
      if (!await usage.tryTake()) throw const _LimitReached();
      final res = await _gemini.json(
        prompt(tastes: tastes, plans: todo, lang: lang),
        schema: schema(keys.keys.toList()),
        system: _system,
        temperature: 0.2,
      );
      final rows = res['matches'];
      if (rows is! List) throw const FormatException('no "matches" list');
      for (final row in rows) {
        if (row is! Map) continue;
        final id = row['id'];
        final score = row['score'];
        // Only our ids, each once; a row without a number score is ignored.
        if (id is! String || !keys.containsKey(id) || out.containsKey(id) || score is! num) continue;
        final reason = row['reason'];
        final result = (score: score.toDouble().clamp(0.0, 1.0), reason: reason is String ? firstSentence(reason) : '');
        out[id] = result;
        _remember(keys[id]!, result);
      }
      lastSource = MatchSource.ai;
    } finally {
      for (final e in keys.entries) {
        _inFlight.remove(e.value);
        mine[e.value]!.complete(out[e.key]);
      }
    }
  }

  void _remember(String key, ({double score, String reason}) value) {
    _cache.remove(key);
    _cache[key] = value;
    while (_cache.length > cacheSize) {
      _cache.remove(_cache.keys.first);
    }
  }

  /// Best first; ties keep their input order.
  static List<MatchResult<Trip>> _sorted(List<MatchResult<Trip>> results) {
    final indexed = [for (var i = 0; i < results.length; i++) (i, results[i])];
    indexed.sort((a, b) {
      final s = b.$2.score.compareTo(a.$2.score);
      return s != 0 ? s : a.$1.compareTo(b.$1);
    });
    return [for (final e in indexed) e.$2];
  }

  @override
  Future<List<MatchResult<PublicProfile>>> rankTravelers({required Trip trip, required List<PublicProfile> travelers}) =>
      _fallback.rankTravelers(trip: trip, travelers: travelers);
}

class _LimitReached implements Exception {
  const _LimitReached();
}

/// The matching service the app uses: Gemini, or the stub when [stub] is set.
MatchingService buildMatchingService({
  required GeminiClient gemini,
  required Db db,
  required PlacesRepository places,
  required String? Function() uid,
  bool stub = useStubMatching,
}) => stub ? StubMatchingService() : GeminiMatchingService.fromServices(gemini: gemini, db: db, places: places, uid: uid);
