import '../../../core/models/models.dart';
import '../../matching/matching_service.dart';

/// Which public plans a traveler may request to join (pure code, before any
/// AI ranking). Wraps the shared [MatchingService.passesHardRules] and also
/// drops finished trips.
///
/// [blocked] holds the users *I* blocked (SafetyRepository.watchBlockedBy).
/// The other direction (the organizer blocked me) is enforced by the
/// Firestore rules when the request is created.
List<Trip> joinablePlans({
  required List<Trip> plans,
  required AppUser me,
  Set<String> blocked = const {},
  DateTime? myStart,
  DateTime? myEnd,
}) =>
    plans
        .where((p) => p.status != TripStatus.completed)
        .where((p) => MatchingService.passesHardRules(
              plan: p,
              me: me,
              blockedEitherWay: blocked,
              myStart: myStart,
              myEnd: myEnd,
            ))
        .toList();

/// "Solo travelers" tab: public plans that have only their organizer so far.
bool isSoloPlan(Trip t) => t.memberIds.length == 1;

/// Best match first; ties keep the earlier trip first.
List<MatchResult<Trip>> sortByScore(List<MatchResult<Trip>> results) => [...results]
  ..sort((a, b) {
    final s = b.score.compareTo(a.score);
    return s != 0 ? s : a.item.startDate.compareTo(b.item.startDate);
  });

/// Spots left under `maxMembers`, or null when there's no limit.
int? spotsLeft(Trip t) {
  final max = t.joinLimits.maxMembers;
  return max == null ? null : (max - t.memberIds.length).clamp(0, max);
}
