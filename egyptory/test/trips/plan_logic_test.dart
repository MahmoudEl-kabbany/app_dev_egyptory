import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/features/trips/data/trip_repository.dart';
import 'package:egyptory/features/trips/logic/group_match.dart';
import 'package:egyptory/features/trips/logic/plan_timeline.dart';
import 'package:egyptory/features/trips/logic/vote_tally.dart';
import 'package:egyptory/features/trips/widgets/place_art.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

Place place(String id, double lat, double lng, {int visit = 60}) =>
    Place(id: id, cityId: 'luxor', nameEn: id, nameAr: id, location: GeoPoint(lat, lng), avgVisitMin: visit);

Stop stop(String id, String placeId, {int order = 0, int duration = 60, String? start}) => Stop(
      id: id,
      dayIndex: 0,
      order: order,
      placeId: placeId,
      placeName: placeId,
      durationMin: duration,
      startTime: start,
    );

void main() {
  group('tallyVotes', () {
    test('counts boosts and vetoes per stop and finds my vote', () {
      final t = tallyVotes(const [
        Vote(stopId: 's1', uid: 'a', type: VoteType.boost),
        Vote(stopId: 's1', uid: 'b', type: VoteType.boost),
        Vote(stopId: 's1', uid: 'c', type: VoteType.veto),
        Vote(stopId: 's2', uid: 'a', type: VoteType.veto),
      ], 'a');
      expect(t['s1']!.boosts, 2);
      expect(t['s1']!.vetoes, 1);
      expect(t['s1']!.mine, VoteType.boost);
      expect(t['s1']!.boosterUids, ['a', 'b']);
      expect(t['s2']!.mine, VoteType.veto);
      expect(t['s3'], isNull);
    });
  });

  group('retime', () {
    final places = {
      'karnak': place('karnak', 25.7188, 32.6573),
      'temple': place('temple', 25.6995, 32.6390), // ~2.8 km away
    };

    test('chains start times with durations and walking minutes', () {
      final out = retime(
        [stop('a', 'karnak', duration: 120, start: '09:00'), stop('b', 'temple')],
        places,
        dayIndex: 0,
      );
      expect(out.map((s) => s.order), [0, 1]);
      expect(out[0].startTime, '09:00');
      expect(out[0].walkMinFromPrev, isNull);
      final walk = out[1].walkMinFromPrev!;
      expect(walk, inInclusiveRange(25, 45));
      expect(parseHm(out[1].startTime), 9 * 60 + 120 + walk);
    });

    test('reordering recomputes order and keeps ids', () {
      final out = retime([stop('b', 'temple', start: '10:00'), stop('a', 'karnak')], places, dayIndex: 0);
      expect(out.map((s) => s.id), ['b', 'a']);
      expect(out.first.startTime, '10:00');
    });

    test('hh:mm helpers', () {
      expect(parseHm('09:30'), 570);
      expect(parseHm('bad'), isNull);
      expect(formatHm(570), '09:30');
      expect(formatHm(24 * 60 + 15), '00:15');
    });
  });

  test('Stop.reason round-trips and survives retime and reorderOnly', () {
    final s = Stop.fromMap('s1', {
      'dayIndex': 0, 'order': 0, 'placeId': 'karnak', 'placeName': 'Karnak',
      'reason': 'Explore ancient history.', 'note': 'Taxi recommended',
    });
    expect(s.reason, 'Explore ancient history.');
    expect(s.toMap()['reason'], 'Explore ancient history.');
    expect(Stop.fromMap('s2', const {'placeId': 'x'}).reason, isNull);
    expect(retime([s], const {}, dayIndex: 0).single.reason, 'Explore ancient history.');
  });

  test('reorderOnly renumbers but keeps planner times and travel minutes', () {
    final planned = [
      stop('a', 'karnak', start: '09:00', duration: 120).copyWith(walkMinFromPrev: 0),
      stop('b', 'temple', order: 5, start: '11:45').copyWith(walkMinFromPrev: 25), // taxi hop
    ];
    final out = reorderOnly(planned, dayIndex: 2);
    expect(out.map((s) => s.order), [0, 1]);
    expect(out.map((s) => s.dayIndex), [2, 2]);
    expect(out.map((s) => s.startTime), ['09:00', '11:45']);
    expect(out[1].walkMinFromPrev, 25);
  });

  test('replaceStops keeps surviving stop ids, deletes removed ones, adds new', () async {
    final db = Db(FakeFirebaseFirestore());
    final repo = TripRepository(db);
    await repo.replaceStops('t1', 0, [stop('', 'karnak'), stop('', 'temple', order: 1)]);
    final first = (await db.stops('t1').orderBy('order').get()).docs.map((d) => d.data()).toList();
    expect(first, hasLength(2));
    final keptId = first[0].id;

    await repo.replaceStops('t1', 0, [first[0].copyWith(order: 0), stop('', 'museum', order: 1)]);
    final second = (await db.stops('t1').orderBy('order').get()).docs.map((d) => d.data()).toList();
    expect(second.map((s) => s.placeId), ['karnak', 'museum']);
    expect(second[0].id, keptId);
  });

  group('groupMatchPercent', () {
    Place tagged(String id, List<String> tags) =>
        Place(id: id, cityId: 'luxor', nameEn: id, nameAr: id, location: const GeoPoint(0, 0), tags: tags);

    test("averages how much of each member's tastes the day covers", () {
      final day = [tagged('karnak', ['ancient-history', 'temples']), tagged('souk', ['bazaars'])];
      // A: 2 of 2 covered, B: 1 of 2 covered -> (100% + 50%) / 2
      expect(groupMatchPercent([['ancient-history', 'bazaars'], ['temples', 'sunsets']], day), 75);
    });

    test('members without tastes are skipped; nothing to measure gives null', () {
      final day = [tagged('karnak', ['temples'])];
      expect(groupMatchPercent([['temples'], []], day), 100);
      expect(groupMatchPercent([[], []], day), isNull);
      expect(groupMatchPercent([['temples']], const []), isNull);
    });
  });

  test('durationLabel', () {
    expect(durationLabel(45), '45 min');
    expect(durationLabel(180), '3 h');
    expect(durationLabel(90), '1 h 30');
  });
}
