import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/features/join/data/join_request_repository.dart';
import 'package:egyptory/features/join/logic/public_plan_filter.dart';
import 'package:egyptory/features/matching/matching_service.dart';
import 'package:egyptory/features/meeting_point/logic/fair_point.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

Trip trip(String id, {
  List<String> members = const ['org'],
  String organizer = 'org',
  JoinLimits limits = const JoinLimits(),
  TripStatus status = TripStatus.planning,
  int inDays = 3,
}) =>
    Trip(
      id: id,
      cityId: 'cairo',
      title: id,
      startDate: DateTime.now().add(Duration(days: inDays)),
      dayCount: 1,
      organizerId: organizer,
      memberIds: members,
      status: status,
      visibility: TripVisibility.public,
      joinLimits: limits,
    );

void main() {
  final me = AppUser(uid: 'me', displayName: 'Me', gender: Gender.male, birthYear: DateTime.now().year - 25);

  group('joinablePlans', () {
    test('drops my own trips, blocked organizers, finished and full trips, and limits I fail', () {
      final plans = [
        trip('ok'),
        trip('mine', members: ['org', 'me']),
        trip('blocked', organizer: 'bad', members: ['bad']),
        trip('done', status: TripStatus.completed),
        trip('full', members: ['org', 'x'], limits: const JoinLimits(maxMembers: 2)),
        trip('women', limits: const JoinLimits(gender: Gender.female)),
        trip('older', limits: const JoinLimits(minAge: 30)),
        trip('range', limits: const JoinLimits(minAge: 20, maxAge: 30)),
      ];
      final out = joinablePlans(plans: plans, me: me, blocked: {'bad'});
      expect(out.map((t) => t.id), ['ok', 'range']);
    });
  });

  test('sortByScore puts the best match first, then the soonest', () {
    final sorted = sortByScore([
      MatchResult(trip('low'), 0.2, ''),
      MatchResult(trip('later', inDays: 9), 0.8, ''),
      MatchResult(trip('sooner', inDays: 2), 0.8, ''),
    ]);
    expect(sorted.map((m) => m.item.id), ['sooner', 'later', 'low']);
  });

  test('spotsLeft and isSoloPlan', () {
    expect(spotsLeft(trip('a')), isNull);
    expect(spotsLeft(trip('b', members: ['org', 'x'], limits: const JoinLimits(maxMembers: 5))), 3);
    expect(isSoloPlan(trip('c')), isTrue);
    expect(isSoloPlan(trip('d', members: ['org', 'x'])), isFalse);
  });

  group('fairPoint', () {
    Place place(String id, double lat, double lng) =>
        Place(id: id, cityId: 'luxor', nameEn: id, nameAr: id, location: GeoPoint(lat, lng));
    final karnak = place('karnak', 25.7188, 32.6573);
    final temple = place('temple', 25.6995, 32.6390);

    test('centroid averages the positions', () {
      final c = centroid(const [LatLng(25.0, 32.0), LatLng(26.0, 33.0)])!;
      expect(c.latitude, closeTo(25.5, 1e-9));
      expect(c.longitude, closeTo(32.5, 1e-9));
      expect(centroid(const []), isNull);
    });

    test('snaps to the place nearest the group centre', () {
      // two people near Karnak, one a bit south: centre is still nearer Karnak
      final f = fairPoint(const [LatLng(25.7190, 32.6570), LatLng(25.7180, 32.6580), LatLng(25.7100, 32.6500)], [karnak, temple])!;
      expect(f.place?.id, 'karnak');
      expect(f.point, const LatLng(25.7188, 32.6573));
    });

    test('falls back to the raw centre with no places, null with no positions', () {
      final f = fairPoint(const [LatLng(25.0, 32.0)], const [])!;
      expect(f.place, isNull);
      expect(f.point, const LatLng(25.0, 32.0));
      expect(fairPoint(const [], [karnak]), isNull);
    });
  });

  test('JoinRequestRepository: request carries tastes, accept adds the member with them, cancel deletes', () async {
    final fake = FakeFirebaseFirestore();
    await fake.doc('trips/t1').set({'organizerId': 'org', 'memberIds': ['org'], 'visibility': 'public'});
    final repo = JoinRequestRepository(Db(fake));

    await repo.sendRequest('t1', 'bob', matchScore: 0.8, tastes: ['street-food']);
    final pending = await repo.watchPending('t1').first;
    expect(pending.single.tastes, ['street-food']);

    await repo.accept('t1', pending.single);
    expect((await fake.doc('trips/t1').get()).data()!['memberIds'], ['org', 'bob']);
    final member = (await fake.doc('trips/t1/members/bob').get()).data()!;
    expect(member['access'], 'vote');
    expect(member['tastes'], ['street-food']);
    expect((await repo.watchMine('t1', 'bob').first)?.status, JoinRequestStatus.accepted);

    await repo.sendRequest('t1', 'eve');
    await repo.cancel('t1', 'eve');
    expect(await repo.watchMine('t1', 'eve').first, isNull);
  });
}
