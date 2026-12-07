import '../../../core/models/models.dart';

/// Votes for one stop, computed on the device from the live `votes` stream so
/// the UI updates instantly (no need to wait for the onVoteWritten function).
class StopVotes {
  final int boosts;
  final int vetoes;
  final VoteType? mine;
  final List<String> boosterUids;

  const StopVotes({this.boosts = 0, this.vetoes = 0, this.mine, this.boosterUids = const []});

  static const empty = StopVotes();
}

Map<String, StopVotes> tallyVotes(Iterable<Vote> votes, String myUid) {
  final byStop = <String, List<Vote>>{};
  for (final v in votes) {
    (byStop[v.stopId] ??= []).add(v);
  }
  return {
    for (final e in byStop.entries)
      e.key: StopVotes(
        boosts: e.value.where((v) => v.type == VoteType.boost).length,
        vetoes: e.value.where((v) => v.type == VoteType.veto).length,
        mine: e.value.where((v) => v.uid == myUid).map((v) => v.type).firstOrNull,
        boosterUids: [
          for (final v in e.value)
            if (v.type == VoteType.boost) v.uid,
        ],
      ),
  };
}
