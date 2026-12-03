import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/db.dart';
import '../../../core/firestore/firestore_paths.dart';
import '../../../core/models/models.dart';

/// OWNER: Mahmoud Ashraf. Trips, members, days, stops, votes, invites.
///
/// Everything the group shares is streamed (StreamProvider / StreamBuilder),
/// so B's edit appears on A's screen instantly (proposal workflow 1).
class TripRepository {
  TripRepository(this._db);

  final Db _db;

  // ---- Reads (live) ----------------------------------------------------------
  Stream<Trip?> watchTrip(String tripId) => _db.trip(tripId).snapshots().map((s) => s.data());

  /// "My trips": every trip where I'm a member.
  Stream<List<Trip>> watchMyTrips(String uid) => _db.trips
      .where('memberIds', arrayContains: uid)
      .orderBy('startDate', descending: true)
      .snapshots()
      .map((q) => q.docs.map((d) => d.data()).toList());

  Stream<List<TripMember>> watchMembers(String tripId) =>
      _db.members(tripId).snapshots().map((q) => q.docs.map((d) => d.data()).toList());

  Stream<List<Stop>> watchStops(String tripId, {int? dayIndex}) {
    Query<Stop> q = _db.stops(tripId);
    if (dayIndex != null) q = q.where('dayIndex', isEqualTo: dayIndex);
    return q.orderBy('order').snapshots().map((s) => s.docs.map((d) => d.data()).toList());
  }

  Stream<List<Vote>> watchVotes(String tripId) =>
      _db.votes(tripId).snapshots().map((q) => q.docs.map((d) => d.data()).toList());

  /// Public plans in a city that haven't started yet (for "Join a trip").
  /// Hard-rule filtering (dates, language, limits, blocks) happens in code
  /// before Rana's MatchingService ranks them.
  Stream<List<Trip>> watchPublicTrips(String cityId) => _db.trips
      .where('visibility', isEqualTo: TripVisibility.public.name)
      .where('cityId', isEqualTo: cityId)
      .where('startDate', isGreaterThanOrEqualTo: Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 1))))
      .orderBy('startDate')
      .snapshots()
      .map((q) => q.docs.map((d) => d.data()).toList());

  // ---- Writes ----------------------------------------------------------------
  /// Creates a trip with the organizer as first member, its days and an
  /// invite code, atomically. Returns the new trip ID.
  Future<String> createTrip({
    required String organizerUid,
    required String cityId,
    required String title,
    required DateTime startDate,
    int dayCount = 1,
    List<String> tastes = const [],
    Pace pace = Pace.medium,
    bool noFeatured = false,
    List<String> languages = const [],
  }) async {
    final tripRef = _db.trips.doc();
    final code = generateInviteCode();
    final trip = Trip(
      id: tripRef.id,
      cityId: cityId,
      title: title,
      startDate: startDate,
      dayCount: dayCount,
      organizerId: organizerUid,
      memberIds: [organizerUid],
      inviteCode: code,
      mergedTastes: tastes,
      pace: pace,
      noFeatured: noFeatured,
      languages: languages,
    );
    final batch = _db.raw.batch()
      ..set(tripRef, trip)
      ..set(_db.members(tripRef.id).doc(organizerUid), TripMember(uid: organizerUid, access: MemberAccess.organizer, tastes: tastes))
      ..set(_db.inviteCodes.doc(code), InviteCode(code: code, tripId: tripRef.id, createdBy: organizerUid));
    for (var i = 0; i < dayCount; i++) {
      batch.set(_db.days(tripRef.id).doc('$i'), TripDay(index: i, date: startDate.add(Duration(days: i))));
    }
    await batch.commit();
    return tripRef.id;
  }

  /// Joins via invite code. The member doc carries the code so security rules
  /// can verify it (see firestore.rules → trips/members). Returns the trip ID.
  Future<String> joinByCode({required String uid, required String code, List<String> tastes = const []}) async {
    final invite = (await _db.inviteCodes.doc(code.toUpperCase()).get()).data();
    if (invite == null) throw StateError('Invalid invite code');
    final batch = _db.raw.batch()
      ..set(_db.raw.doc('${Col.trips}/${invite.tripId}/${Col.members}/$uid'), {
        ...TripMember(uid: uid, access: invite.access, tastes: tastes).toMap(),
        'inviteCode': invite.code,
      })
      ..update(_db.raw.doc('${Col.trips}/${invite.tripId}'), {
        'memberIds': FieldValue.arrayUnion([uid]),
      });
    await batch.commit();
    return invite.tripId;
  }

  /// Organizer only (rules enforce it).
  Future<void> setStatus(String tripId, TripStatus status) => _db.trip(tripId).update({'status': status.name});

  Future<void> lockPlan(String tripId) => setStatus(tripId, TripStatus.locked);

  /// Replace a day's stops (e.g. after the planner generates or "Rebuild from here").
  Future<void> replaceStops(String tripId, int dayIndex, List<Stop> stops) async {
    final existing = await _db.stops(tripId).where('dayIndex', isEqualTo: dayIndex).get();
    final batch = _db.raw.batch();
    for (final d in existing.docs) {
      batch.delete(d.reference);
    }
    for (final s in stops) {
      batch.set(s.id.isEmpty ? _db.stops(tripId).doc() : _db.stops(tripId).doc(s.id), s);
    }
    await batch.commit();
  }

  /// One vote per user per stop. Counts are aggregated by the
  /// `onVoteWritten` Cloud Function into stop.boostCount / vetoCount.
  Future<void> vote(String tripId, String stopId, String uid, VoteType type) =>
      _db.votes(tripId).doc(DocIds.vote(stopId, uid)).set(Vote(stopId: stopId, uid: uid, type: type));

  Future<void> clearVote(String tripId, String stopId, String uid) =>
      _db.votes(tripId).doc(DocIds.vote(stopId, uid)).delete();

  static const _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // no 0/O/1/I
  static String generateInviteCode([Random? rng]) {
    final r = rng ?? Random.secure();
    return List.generate(6, (_) => _codeAlphabet[r.nextInt(_codeAlphabet.length)]).join();
  }
}
