import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/firestore/db.dart';
import '../../../core/firestore/firestore_paths.dart';
import '../../../core/models/models.dart';
import '../../../core/services/gemini_client.dart';
import '../../snap/gemini_snap_service.dart' show AiUsageCounter;
import 'review_summary_service.dart';

/// `--dart-define=STUB_REVIEW_SUMMARY=true` keeps the stub (no summary, no AI
/// calls), like STUB_SNAP and STUB_MATCHING.
const bool useStubReviewSummary = bool.fromEnvironment('STUB_REVIEW_SUMMARY');

/// Fewer usable reviews than this and there is nothing to summarise.
const int minSummaryReviews = 3;

/// The longest summary, in sentences.
const int maxSummarySentences = 3;

/// The longest summary, in words: the callout on the reviews tab is about three
/// lines on a phone. Whole sentences are dropped from the end to fit.
const int maxSummaryWords = 45;

/// The longest review text sent to the model, in characters.
const int _maxReviewChars = 600;

/// At most this many reviews go into one prompt (the first ones passed in).
const int _maxReviewsInPrompt = 40;

/// Why the last [GeminiReviewSummaryService.summarize] returned what it did.
/// For tests and the debug log only.
enum SummarySource {
  /// Gemini wrote it (and it was cached).
  ai,

  /// Reused from `reviewSummaries/`, no Gemini call.
  cache,

  /// Fewer than [minSummaryReviews] usable reviews: null, no call.
  tooFew,

  /// Today's AI allowance is used up (or signed out): null.
  limit,

  /// Gemini took longer than the timeout: null.
  timeout,

  /// Gemini or the data failed, or the answer was empty: null.
  error,
}

/// The real [ReviewSummaryService] (AI rule: the model handles words, every
/// claim comes from our data): a 2-3 sentence summary built ONLY from the
/// reviews passed in. Gemini goes through [GeminiClient]; the summary is
/// cached in `reviewSummaries/{placeId_nationality_lang}` with the review
/// count, and regenerated when the count changes.
///
/// Never throws: any problem returns null and the reviews tab hides the
/// section.
class GeminiReviewSummaryService implements ReviewSummaryService {
  GeminiReviewSummaryService({
    required this._gemini,
    required this._db,
    required String? Function() uid,
    DateTime Function()? now,
    this.timeout = const Duration(seconds: 8),
  }) : usage = AiUsageCounter(db: _db, uid: uid, now: now);

  final GeminiClient _gemini;
  final Db _db;
  final AiUsageCounter usage;
  final Duration timeout;

  /// Why the last call returned what it did.
  SummarySource? lastSource;

  /// Calls in flight, so the same summary asked for twice at once (a rebuild)
  /// costs one Gemini call and one usage.
  final Map<String, Future<String?>> _inFlight = {};

  static const String system =
      'You write a very short summary of what a group of travellers wrote about one place in Egypt. '
      'Use ONLY what the reviews below say. Never add a fact, number, name, date, price or opening time that the '
      'reviews do not state. Never mention names, user ids or star counts, and do not quote a review. '
      'Write 2 short sentences, about 30 to 40 words in total, never more than 45. Lead with the most useful '
      'practical tip several reviews repeat (for example when to go, crowds, heat, guides, tickets or photos), '
      'then what they like most. Mention a disagreement only if it is clear and important. Use plain, direct '
      'language, like a friendly local guide. Start directly with the content: the screen already says whose '
      'reviews these are, so do not name the nationality, do not say "the reviews say" and do not open with a '
      'heading. No lists, no markdown, no emoji, no quotation marks.';

  /// The Gemini prompt for [reviews]: rating and text only, never names or ids.
  static String prompt({required String nationality, required String lang, required List<Review> reviews}) {
    final b = StringBuffer()
      ..writeln('Write in ${lang == 'ar' ? 'Arabic (Modern Standard Arabic)' : 'English'}.')
      ..writeln('The ${reviews.length} reviews are by travellers with the nationality code $nationality:');
    for (final (i, r) in reviews.indexed) {
      b.writeln('Review ${i + 1} (${r.rating}/5): ${_clip(r.text)}');
    }
    return b.toString();
  }

  static String _clip(String text) {
    final t = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return t.length <= _maxReviewChars ? t : '${t.substring(0, _maxReviewChars)}…';
  }

  /// 'en' or 'ar': anything starting with 'ar' (e.g. 'ar-EG') is Arabic.
  static String normalizeLang(String lang) => lang.toLowerCase().startsWith('ar') ? 'ar' : 'en';

  /// [text] tidied and cut to at most [maxSummarySentences] sentences:
  /// whitespace collapsed, markdown and list marks removed, and trailing
  /// sentences dropped while it is over [maxSummaryWords]. Empty if nothing is left.
  static String clean(String text) {
    final t = text.replaceAll(RegExp(r'[*_`#>]+'), '').replaceAll(RegExp(r'(^|\s)[-•]\s+'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.isEmpty) return '';
    final sentences = RegExp(r'[^.!?؟]+(?:[.!?؟]+|$)').allMatches(t).map((m) => m.group(0)!.trim()).where((s) => s.isNotEmpty).toList();
    final kept = sentences.take(maxSummarySentences).toList();
    int words(List<String> s) => s.join(' ').split(' ').where((w) => w.isNotEmpty).length;
    while (kept.length > 1 && words(kept) > maxSummaryWords) {
      kept.removeLast();
    }
    return kept.join(' ');
  }

  @override
  Future<String?> summarize({required String placeId, required String nationality, required String lang, required List<Review> reviews}) async {
    final usable = [
      for (final r in reviews)
        if (!r.hidden && r.text.trim().isNotEmpty) r,
    ];
    if (usable.length < minSummaryReviews) {
      lastSource = SummarySource.tooFew;
      return null;
    }
    final language = normalizeLang(lang);
    final id = DocIds.reviewSummary(placeId, nationality, language);
    final key = '$id:${usable.length}';
    final running = _inFlight[key];
    if (running != null) return running;
    // A block body: remove() returns the future itself, and whenComplete would wait on it.
    final job = _summarize(id, placeId, nationality, language, usable).whenComplete(() {
      _inFlight.remove(key);
    });
    _inFlight[key] = job;
    return job;
  }

  Future<String?> _summarize(String id, String placeId, String nationality, String lang, List<Review> usable) async {
    try {
      return await _load(id, placeId, nationality, lang, usable).timeout(timeout);
    } on TimeoutException {
      debugPrint('GeminiReviewSummaryService: no answer within ${timeout.inSeconds} s ($id)');
      lastSource = SummarySource.timeout;
      return null;
    } catch (e) {
      debugPrint('GeminiReviewSummaryService: $e');
      lastSource = SummarySource.error;
      return null;
    }
  }

  Future<String?> _load(String id, String placeId, String nationality, String lang, List<Review> usable) async {
    final cached = await _cached(id, usable.length);
    if (cached != null) {
      lastSource = SummarySource.cache;
      return cached;
    }
    if (!await usage.tryTake()) {
      debugPrint('GeminiReviewSummaryService: no AI allowance left (or signed out)');
      lastSource = SummarySource.limit;
      return null;
    }
    final raw = await _gemini.text(
      prompt(nationality: nationality, lang: lang, reviews: usable.take(_maxReviewsInPrompt).toList()),
      system: system,
      temperature: 0.25,
    );
    final text = clean(raw);
    if (text.isEmpty) {
      debugPrint('GeminiReviewSummaryService: empty answer from Gemini: "$raw"');
      lastSource = SummarySource.error;
      return null;
    }
    lastSource = SummarySource.ai;
    await _store(id, placeId, nationality, lang, text, usable.length);
    return text;
  }

  /// The cached text if it was made from the same number of reviews.
  Future<String?> _cached(String id, int count) async {
    try {
      final hit = (await _db.reviewSummaries.doc(id).get()).data();
      if (hit != null && hit.reviewCount == count && hit.text.trim().isNotEmpty) return hit.text;
    } catch (e) {
      debugPrint('GeminiReviewSummaryService cache read: $e');
    }
    return null;
  }

  Future<void> _store(String id, String placeId, String nationality, String lang, String text, int count) async {
    try {
      await _db.reviewSummaries
          .doc(id)
          .set(ReviewSummary(id: id, placeId: placeId, nationality: nationality, lang: lang, text: text, reviewCount: count));
    } catch (e) {
      debugPrint('GeminiReviewSummaryService cache write: $e');
    }
  }
}

/// The summary service the app uses: Gemini, or the stub with
/// `--dart-define=STUB_REVIEW_SUMMARY=true`.
ReviewSummaryService buildReviewSummaryService({
  required GeminiClient gemini,
  required Db db,
  required String? Function() uid,
  bool stub = useStubReviewSummary,
}) => stub ? StubReviewSummaryService() : GeminiReviewSummaryService(gemini: gemini, db: db, uid: uid);
