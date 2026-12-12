import 'dart:async';

import 'package:egyptory/core/config/app_config.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/firestore/firestore_paths.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/services/gemini_client.dart';
import 'package:egyptory/features/place/data/gemini_review_summary_service.dart';
import 'package:egyptory/features/place/data/review_summary_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

// ---- data -------------------------------------------------------------------

Review review(int i, {int rating = 4, String? text, bool hidden = false, String nationality = 'FR'}) => Review(
  id: 'r$i',
  targetType: ReviewTargetType.place,
  targetId: 'luxor-karnak',
  authorId: 'secret-author-uid-$i',
  authorName: 'Secret Author $i',
  authorNationality: nationality,
  rating: rating,
  text: text ?? 'Review text number $i about the temple.',
  hidden: hidden,
);

List<Review> reviews(int n) => [for (var i = 1; i <= n; i++) review(i)];

const goodSummary = 'Visitors agree the site is huge. Most suggest coming early to avoid the crowds. Several advise bringing water.';

// ---- fakes ------------------------------------------------------------------

class FakeGemini extends GeminiClient {
  Future<String> Function(String prompt) onText = (_) async => goodSummary;
  int calls = 0;
  final prompts = <String>[];
  final systems = <String?>[];
  final temperatures = <double>[];

  @override
  Future<String> text(String prompt, {String? system, double temperature = AppConfig.narrationTemperature}) {
    calls++;
    prompts.add(prompt);
    systems.add(system);
    temperatures.add(temperature);
    return onText(prompt);
  }
}

class Harness {
  Harness({String? uid = 'u1', Duration timeout = const Duration(seconds: 8), Db? sharedDb}) : db = sharedDb ?? Db(FakeFirebaseFirestore()) {
    service = GeminiReviewSummaryService(gemini: gemini, db: db, uid: () => uid, now: () => today, timeout: timeout);
  }

  static final today = DateTime(2026, 12, 8);
  final Db db;
  final gemini = FakeGemini();
  late final GeminiReviewSummaryService service;

  Future<String?> summarize({String lang = 'en', List<Review>? list, String nationality = 'FR'}) =>
      service.summarize(placeId: 'luxor-karnak', nationality: nationality, lang: lang, reviews: list ?? reviews(3));

  Future<int> usageCount() async => ((await db.aiUsage.doc(DocIds.aiUsage('u1', today)).get()).data()?['count'] as num?)?.toInt() ?? 0;

  Future<ReviewSummary?> cached(String lang, {String nationality = 'FR'}) async =>
      (await db.reviewSummaries.doc(DocIds.reviewSummary('luxor-karnak', nationality, lang)).get()).data();
}

void main() {
  group('GeminiReviewSummaryService', () {
    test('fewer than 3 reviews: null, no Gemini call, no usage, nothing cached', () async {
      final h = Harness();
      expect(await h.summarize(list: reviews(2)), isNull);
      expect(await h.summarize(list: const []), isNull);
      expect(h.service.lastSource, SummarySource.tooFew);
      expect(h.gemini.calls, 0);
      expect(await h.usageCount(), 0);
      expect(await h.cached('en'), isNull);
    });

    test('hidden reviews and reviews with no text do not count', () async {
      final h = Harness();
      final list = [review(1), review(2), review(3, hidden: true), review(4, text: '   ')];
      expect(await h.summarize(list: list), isNull);
      expect(h.gemini.calls, 0);
      expect(minSummaryReviews, 3);
    });

    test('valid output: the summary, one call, one usage, cached with the count', () async {
      final h = Harness();
      expect(await h.summarize(), goodSummary);
      expect(h.service.lastSource, SummarySource.ai);
      expect(h.gemini.calls, 1);
      expect(await h.usageCount(), 1);
      final saved = await h.cached('en');
      expect(saved!.text, goodSummary);
      expect(saved.reviewCount, 3);
      expect(saved.placeId, 'luxor-karnak');
      expect(saved.nationality, 'FR');
      expect(saved.lang, 'en');
      expect(h.gemini.temperatures.single, inInclusiveRange(0.2, 0.3));
    });

    test('the prompt has ratings, texts and the nationality code only: no names or user ids', () async {
      final h = Harness();
      await h.summarize(
        list: [
          review(1, rating: 5, text: 'Magnifique. Venez tôt.'),
          review(2),
          review(3),
        ],
      );
      final sent = '${h.gemini.systems.single}\n${h.gemini.prompts.single}';
      for (final secret in ['Secret Author', 'secret-author-uid', 'r1', 'luxor-karnak']) {
        expect(sent, isNot(contains(secret)), reason: secret);
      }
      expect(sent, contains('Review 1 (5/5): Magnifique. Venez tôt.'));
      expect(sent, contains('nationality code FR'));
      expect(sent, contains('Write in English'));
      // The rules the model must follow.
      expect(h.gemini.systems.single, contains('ONLY what the reviews'));
      expect(h.gemini.systems.single, contains('star counts'));
      expect(h.gemini.systems.single, contains('never more than 45'));
    });

    test('long output is cut to 3 sentences, markdown removed', () async {
      final h = Harness();
      h.gemini.onText = (_) async => '**Visitors agree it is big.** It gets hot at noon! Bring water? Go early. Book a guide.';
      expect(await h.summarize(), 'Visitors agree it is big. It gets hot at noon! Bring water?');
      expect((await h.cached('en'))!.text, 'Visitors agree it is big. It gets hot at noon! Bring water?');
    });

    test('2 sentences or fewer are left alone', () async {
      final h = Harness();
      h.gemini.onText = (_) async => '  Everyone loved   the site.\nGo early.  ';
      expect(await h.summarize(), 'Everyone loved the site. Go early.');
    });

    test('empty after trimming: null and not cached', () async {
      final h = Harness();
      for (final blank in ['', '   \n ', '**', '* - *']) {
        h.gemini.onText = (_) async => blank;
        expect(await h.summarize(), isNull, reason: 'blank: "$blank"');
        expect(h.service.lastSource, SummarySource.error);
      }
      expect(await h.cached('en'), isNull);
    });

    test('timeout: null, never throws', () async {
      final h = Harness(timeout: const Duration(milliseconds: 40));
      h.gemini.onText = (_) => Completer<String>().future; // never answers
      expect(await h.summarize(), isNull);
      expect(h.service.lastSource, SummarySource.timeout);
      expect(await h.cached('en'), isNull);
    });

    test('Gemini throws: null, never throws', () async {
      final h = Harness();
      h.gemini.onText = (_) async => throw StateError('boom');
      expect(await h.summarize(), isNull);
      expect(h.service.lastSource, SummarySource.error);
    });

    test('daily AI limit used up: null and no Gemini call', () async {
      final h = Harness();
      await h.db.aiUsage.doc(DocIds.aiUsage('u1', Harness.today)).set({'count': AppConfig.dailySnapLimit});
      expect(await h.summarize(), isNull);
      expect(h.service.lastSource, SummarySource.limit);
      expect(h.gemini.calls, 0);
      expect(await h.usageCount(), AppConfig.dailySnapLimit);
    });

    test('signed out: null and no Gemini call', () async {
      final h = Harness(uid: null);
      expect(await h.summarize(), isNull);
      expect(h.service.lastSource, SummarySource.limit);
      expect(h.gemini.calls, 0);
    });

    test('cache hit: no second call and no second usage, even from a new service', () async {
      final h = Harness();
      expect(await h.summarize(), goodSummary);
      expect(await h.summarize(), goodSummary);
      expect(h.gemini.calls, 1);
      expect(h.service.lastSource, SummarySource.cache);
      expect(await h.usageCount(), 1);

      // A fresh service (a new app launch) with the same Firestore reuses it too.
      final again = Harness(sharedDb: h.db);
      expect(await again.summarize(), goodSummary);
      expect(again.gemini.calls, 0);
    });

    test('review count changes: a new summary is written', () async {
      final h = Harness();
      expect(await h.summarize(list: reviews(3)), goodSummary);
      h.gemini.onText = (_) async => 'Now four reviews agree it is crowded. Go early.';
      expect(await h.summarize(list: reviews(4)), 'Now four reviews agree it is crowded. Go early.');
      expect(h.gemini.calls, 2);
      expect(await h.usageCount(), 2);
      final saved = await h.cached('en');
      expect(saved!.reviewCount, 4);
      expect(saved.text, startsWith('Now four'));
      // ...and that one is the cache from now on.
      expect(await h.summarize(list: reviews(4)), startsWith('Now four'));
      expect(h.gemini.calls, 2);
    });

    test('a different nationality has its own summary', () async {
      final h = Harness();
      await h.summarize(nationality: 'FR');
      h.gemini.onText = (_) async => 'Germans found it hot. Bring a hat.';
      expect(
        await h.summarize(
          nationality: 'DE',
          list: [for (var i = 1; i <= 3; i++) review(i, nationality: 'DE')],
        ),
        startsWith('Germans'),
      );
      expect(h.gemini.calls, 2);
      expect((await h.cached('en', nationality: 'FR'))!.text, goodSummary);
      expect((await h.cached('en', nationality: 'DE'))!.text, startsWith('Germans'));
    });

    test('English and Arabic are separate summaries, each in its own language', () async {
      final h = Harness();
      expect(await h.summarize(lang: 'en'), goodSummary);
      h.gemini.onText = (_) async => 'يتفق الزوار على أن الموقع ضخم؟ يُنصح بالحضور مبكراً. يوصون بإحضار الماء. وأخيراً جملة رابعة.';
      final ar = await h.summarize(lang: 'ar-EG');
      expect(ar, 'يتفق الزوار على أن الموقع ضخم؟ يُنصح بالحضور مبكراً. يوصون بإحضار الماء.');
      expect(h.gemini.calls, 2);
      expect(h.gemini.prompts.last, contains('Write in Arabic'));
      expect(h.gemini.prompts.first, contains('Write in English'));
      expect((await h.cached('ar'))!.text, ar);
      expect((await h.cached('en'))!.text, goodSummary);
      // Each is cached on its own: no new calls.
      expect(await h.summarize(lang: 'en'), goodSummary);
      expect(await h.summarize(lang: 'ar'), ar);
      expect(h.gemini.calls, 2);
    });

    test('the same summary asked for twice at once costs one call', () async {
      final h = Harness();
      final gate = Completer<String>();
      h.gemini.onText = (_) => gate.future;
      final a = h.summarize();
      final b = h.summarize();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      gate.complete(goodSummary);
      expect(await a, goodSummary);
      expect(await b, goodSummary);
      expect(h.gemini.calls, 1);
      expect(await h.usageCount(), 1);
    });

    test('clean() and normalizeLang()', () {
      expect(GeminiReviewSummaryService.clean('One. Two. Three. Four.'), 'One. Two. Three.');
      expect(GeminiReviewSummaryService.clean('No full stop here'), 'No full stop here');
      expect(GeminiReviewSummaryService.clean('- one\n- two'), 'one two');
      // Over the word limit: whole sentences are dropped from the end, the first always stays.
      final long = 'Go early. ${'Word ' * 30}one. ${'Word ' * 30}two.';
      expect(GeminiReviewSummaryService.clean(long), 'Go early. ${'Word ' * 30}one.');
      expect(GeminiReviewSummaryService.clean('${'Word ' * 60}only.'), '${'Word ' * 60}only.');
      expect(GeminiReviewSummaryService.normalizeLang('ar-EG'), 'ar');
      expect(GeminiReviewSummaryService.normalizeLang('AR'), 'ar');
      expect(GeminiReviewSummaryService.normalizeLang('en-US'), 'en');
      expect(GeminiReviewSummaryService.normalizeLang('fr'), 'en');
    });
  });

  group('buildReviewSummaryService', () {
    test('stub: no summary and no AI call', () async {
      final gemini = FakeGemini();
      final service = buildReviewSummaryService(gemini: gemini, db: Db(FakeFirebaseFirestore()), uid: () => 'u1', stub: true);
      expect(service, isA<StubReviewSummaryService>());
      expect(await service.summarize(placeId: 'p', nationality: 'FR', lang: 'en', reviews: reviews(5)), isNull);
      expect(gemini.calls, 0);
    });

    test('real: the Gemini service', () {
      final service = buildReviewSummaryService(gemini: FakeGemini(), db: Db(FakeFirebaseFirestore()), uid: () => 'u1', stub: false);
      expect(service, isA<GeminiReviewSummaryService>());
    });
  });
}
