import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/features/trips/data/trip_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Db db;
  late TripRepository repo;

  setUp(() {
    db = Db(FakeFirebaseFirestore());
    repo = TripRepository(db);
  });

  Future<String> newTrip() => repo.createTrip(
        organizerUid: 'alice',
        cityId: 'luxor',
        title: 'Luxor',
        startDate: DateTime(2026, 12, 20),
        dayCount: 2,
        tastes: const ['sunsets'],
      );

  test('createTrip writes trip, organizer member, days and invite code', () async {
    final id = await newTrip();
    final trip = (await repo.getTrip(id))!;
    expect(trip.memberIds, ['alice']);
    expect(trip.status, TripStatus.planning);
    expect((await db.members(id).doc('alice').get()).data()!.access, MemberAccess.organizer);
    expect((await db.days(id).get()).docs, hasLength(2));
    final invite = (await repo.getInviteCode(trip.inviteCode!))!;
    expect(invite.tripId, id);
    expect(invite.access, MemberAccess.vote);
  });

  test('joinByCode adds the member doc and keeps memberIds in sync', () async {
    final id = await newTrip();
    final code = (await repo.getTrip(id))!.inviteCode!;
    final joined = await repo.joinByCode(uid: 'bob', code: code.toLowerCase(), tastes: const ['street-food']);
    expect(joined, id);
    final trip = (await repo.getTrip(id))!;
    expect(trip.memberIds, containsAll(['alice', 'bob']));
    final bob = (await db.members(id).doc('bob').get()).data()!;
    expect(bob.access, MemberAccess.vote);
    expect(bob.tastes, ['street-food']);
  });

  test('joining twice (e.g. a double tap) keeps the first membership untouched', () async {
    final id = await newTrip();
    final code = (await repo.getTrip(id))!.inviteCode!;
    await repo.joinByCode(uid: 'bob', code: code, tastes: const ['street-food']);
    expect(await repo.joinByCode(uid: 'bob', code: code, tastes: const ['bazaars']), id);
    expect((await db.members(id).doc('bob').get()).data()!.tastes, ['street-food']);
    expect((await repo.getTrip(id))!.memberIds, ['alice', 'bob']);
  });

  test('joinByCode with an unknown code throws', () async {
    expect(() => repo.joinByCode(uid: 'bob', code: 'ZZZZZZ'), throwsStateError);
  });

  test('inviteCodeFor reuses the vote code and creates/remembers an edit code', () async {
    final id = await newTrip();
    var trip = (await repo.getTrip(id))!;
    expect(await repo.inviteCodeFor(trip, MemberAccess.vote, 'alice'), trip.inviteCode);
    final edit = await repo.inviteCodeFor(trip, MemberAccess.edit, 'alice');
    expect((await repo.getInviteCode(edit))!.access, MemberAccess.edit);
    trip = (await repo.getTrip(id))!;
    expect(trip.accessCodes['edit'], edit);
    expect(await repo.inviteCodeFor(trip, MemberAccess.edit, 'alice'), edit); // reused
  });

  test('mergeTastes stores the merged tastes of all members', () async {
    final id = await newTrip();
    await repo.joinByCode(uid: 'bob', code: (await repo.getTrip(id))!.inviteCode!, tastes: const ['street-food']);
    await repo.mergeTastes(id, (lists) => (merged: {for (final l in lists) ...l}.toList(), conflicts: const ['x']));
    final trip = (await repo.getTrip(id))!;
    expect(trip.mergedTastes, unorderedEquals(['sunsets', 'street-food']));
    expect(trip.tasteConflicts, ['x']);
  });

  test('leaveTrip removes the member doc and the uid', () async {
    final id = await newTrip();
    await repo.joinByCode(uid: 'bob', code: (await repo.getTrip(id))!.inviteCode!);
    await repo.leaveTrip(id, 'bob');
    expect((await repo.getTrip(id))!.memberIds, ['alice']);
    expect((await db.members(id).doc('bob').get()).exists, isFalse);
  });

  test('parseInviteCode accepts bare codes and deep links', () {
    expect(TripRepository.parseInviteCode('abc234'), 'ABC234');
    expect(TripRepository.parseInviteCode('egyptory://invite/K7P2QX'), 'K7P2QX');
    expect(TripRepository.parseInviteCode('hello'), isNull);
    expect(TripRepository.parseInviteCode('ABC10O'), isNull); // 0/O/1/I are never used
  });
}
