import '../../core/models/models.dart';

/// One ranked result with the AI's one-line reason.
class MatchResult<T> {
  final T item;
  final double score; // 0..1, shown as "92% match"
  final String reason; // "You both picked street food, Fatimid history and a slow pace."
  const MatchResult(this.item, this.score, this.reason);
}

/// CONTRACT, provided by Rana Ali (AI travel matching, proposal 4D).
/// Consumed by Mahmoud Ashraf: "Join a trip" (Fig. 7) and join requests
/// (Fig. 8, match %).
///
/// Code filters by HARD rules first (same city, overlapping dates, shared
/// language, creator's limits, blocked users). Only the survivors are
/// passed here and Gemini ranks them by taste and pace. The creator always
/// decides.
abstract class MatchingService {
  /// Rank public plans for a solo traveler.
  Future<List<MatchResult<Trip>>> rankPlans({required AppUser me, required List<String> myTastes, required List<Trip> plans});

  /// Rank solo travelers / requesters for a group's trip.
  Future<List<MatchResult<PublicProfile>>> rankTravelers({required Trip trip, required List<PublicProfile> travelers});

  /// The hard-rule filter (pure code). Shared by both sides; implemented here
  /// so Rana and Ashraf use the same rules.
  static bool passesHardRules({
    required Trip plan,
    required AppUser me,
    required Set<String> blockedEitherWay,
    DateTime? myStart,
    DateTime? myEnd,
  }) {
    if (blockedEitherWay.contains(plan.organizerId)) return false;
    if (plan.memberIds.contains(me.uid)) return false;
    final l = plan.joinLimits;
    if (l.gender != null && l.gender != me.gender) return false;
    final age = me.age;
    if (l.minAge != null && (age == null || age < l.minAge!)) return false;
    if (l.maxAge != null && (age == null || age > l.maxAge!)) return false;
    if (l.maxMembers != null && plan.memberIds.length >= l.maxMembers!) return false;
    if (plan.languages.isNotEmpty && me.languages.isNotEmpty && !plan.languages.any(me.languages.contains)) {
      return false;
    }
    if (myStart != null && myEnd != null) {
      final overlaps = !plan.endDate.isBefore(myStart) && !plan.startDate.isAfter(myEnd);
      if (!overlaps) return false;
    }
    return true;
  }
}

/// STUB: keeps the input order, score from simple tag overlap, empty reason.
/// TODO(rana): GeminiMatchingService (structured output: [{id, score, reason}]).
class StubMatchingService implements MatchingService {
  @override
  Future<List<MatchResult<Trip>>> rankPlans({required AppUser me, required List<String> myTastes, required List<Trip> plans}) async {
    double overlap(Trip t) {
      if (myTastes.isEmpty || t.mergedTastes.isEmpty) return 0;
      final common = t.mergedTastes.where(myTastes.contains).length;
      return common / myTastes.length;
    }

    return [for (final p in plans) MatchResult(p, overlap(p), '')];
  }

  @override
  Future<List<MatchResult<PublicProfile>>> rankTravelers({required Trip trip, required List<PublicProfile> travelers}) async =>
      [for (final t in travelers) MatchResult(t, 0, '')];
}
