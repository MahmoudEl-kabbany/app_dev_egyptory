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
  Stream<Trip?> watchTrip(String tripId) =>
      _db.trip(tripId).snapshots().map((s) => s.data());

  /// "My trips": every trip where I'm a member.
  Query<Trip> _myTrips(String uid) => _db.trips
      .where('memberIds', arrayContains: uid)
      .orderBy('startDate', descending: true);

  Stream<List<Trip>> watchMyTrips(String uid) =>
      _myTrips(uid).snapshots().map((q) => q.docs.map((d) => d.data()).toList());

  Future<({String tripId, String stopId})?> findCompletedTripStop(String uid, String placeId) async {
    final trips = await _myTrips(uid).get();
    for (final doc in trips.docs) {
      if (doc.data().status != TripStatus.completed) continue;
      final stops = await _db.stops(doc.id).where('placeId', isEqualTo: placeId).limit(1).get();
      if (stops.docs.isNotEmpty) return (tripId: doc.id, stopId: stops.docs.first.id);
    }
    return null;
  }

  Stream<List<TripMember>> watchMembers(String tripId) => _db
      .members(tripId)
      .snapshots()
      .map((q) => q.docs.map((d) => d.data()).toList());

  Stream<List<Stop>> watchStops(String tripId, {int? dayIndex}) {
    Query<Stop> q = _db.stops(tripId);
    if (dayIndex != null) q = q.where('dayIndex', isEqualTo: dayIndex);
    return q
        .orderBy('order')
        .snapshots()
        .map((s) => s.docs.map((d) => d.data()).toList());
  }

  Stream<List<Vote>> watchVotes(String tripId) => _db
      .votes(tripId)
      .snapshots()
      .map((q) => q.docs.map((d) => d.data()).toList());

  /// Public plans in a city that haven't started yet (for "Join a trip").
  /// Hard-rule filtering (dates, language, limits, blocks) happens in code
  /// before Rana's MatchingService ranks them.
  Stream<List<Trip>> watchPublicTrips(String cityId) => _db.trips
      .where('visibility', isEqualTo: TripVisibility.public.name)
      .where('cityId', isEqualTo: cityId)
      .where(
        'startDate',
        isGreaterThanOrEqualTo: Timestamp.fromDate(
          DateTime.now().subtract(const Duration(days: 1)),
        ),
      )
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
    bool isFamilyTrip = false,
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
      isFamilyTrip: isFamilyTrip,
      languages: languages,
    );
    final batch = _db.raw.batch()
      ..set(tripRef, trip)
      ..set(
        _db.members(tripRef.id).doc(organizerUid),
        TripMember(
          uid: organizerUid,
          access: MemberAccess.organizer,
          tastes: tastes,
        ),
      )
      ..set(
        _db.inviteCodes.doc(code),
        InviteCode(code: code, tripId: tripRef.id, createdBy: organizerUid),
      );
    for (var i = 0; i < dayCount; i++) {
      batch.set(
        _db.days(tripRef.id).doc('$i'),
        TripDay(
          index: i,
          date: startDate.add(Duration(days: i)),
        ),
      );
    }
    await batch.commit();
    return tripRef.id;
  }

  /// Joins via invite code. The member doc carries the code so security rules
  /// can verify it (see firestore.rules → trips/members). Returns the trip ID.
  Future<String> joinByCode({
    required String uid,
    required String code,
    List<String> tastes = const [],
  }) async {
    final invite = (await _db.inviteCodes.doc(code.toUpperCase()).get()).data();
    if (invite == null) throw StateError('Invalid invite code');
    // Already a member (e.g. a second tap)? Re-joining would overwrite the
    // member doc, which the rules rightly refuse, so just open the trip.
    // Non-members can't read the members collection: that read throws.
    try {
      if ((await _db.members(invite.tripId).doc(uid).get()).exists) {
        return invite.tripId;
      }
    } on FirebaseException {
      // not a member yet
    }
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
  Future<void> setStatus(String tripId, TripStatus status) =>
      _db.trip(tripId).update({'status': status.name});

  Future<void> lockPlan(String tripId) => setStatus(tripId, TripStatus.locked);

  /// Replace a day's stops (planner output, "Rebuild from here", manual edits).
  /// Stops that keep their id are overwritten in place (so their votes stay
  /// attached); stops no longer in the list are deleted; new stops (empty id)
  /// get fresh ids.
  /// [editedBy] (the signed-in user) is stamped on every stop written, so the
  /// onStopWritten push can leave out whoever made the change. The function's
  /// own auth info for the write isn't reliable enough for that.
  Future<void> replaceStops(
    String tripId,
    int dayIndex,
    List<Stop> stops, {
    String? editedBy,
  }) async {
    final existing = await _db
        .stops(tripId)
        .where('dayIndex', isEqualTo: dayIndex)
        .get();
    final keep = {
      for (final s in stops)
        if (s.id.isNotEmpty) s.id,
    };
    final batch = _db.raw.batch();
    for (final d in existing.docs) {
      if (!keep.contains(d.id)) batch.delete(d.reference);
    }
    for (final s in stops) {
      final ref = s.id.isEmpty ? _db.stops(tripId).doc() : _db.stops(tripId).doc(s.id);
      batch.set(ref, s);
      if (editedBy != null) batch.update(ref, {'editedBy': editedBy});
    }
    await batch.commit();
  }

  /// One vote per user per stop. Counts are aggregated by the
  /// `onVoteWritten` Cloud Function into stop.boostCount / vetoCount.
  Future<void> vote(String tripId, String stopId, String uid, VoteType type) =>
      _db
          .votes(tripId)
          .doc(DocIds.vote(stopId, uid))
          .set(Vote(stopId: stopId, uid: uid, type: type));

  Future<void> clearVote(String tripId, String stopId, String uid) =>
      _db.votes(tripId).doc(DocIds.vote(stopId, uid)).delete();

  // ---- Invites, tastes, membership (Phase 1) ---------------------------------
  Future<Trip?> getTrip(String tripId) async =>
      (await _db.trip(tripId).get()).data();

  Future<InviteCode?> getInviteCode(String code) async =>
      (await _db.inviteCodes.doc(code.toUpperCase()).get()).data();

  /// Invite code for [access]. Vote access uses the trip's default code; other
  /// levels are created once by the organizer and remembered in
  /// `trip.accessCodes` (invite codes can't be listed, by design).
  Future<String> inviteCodeFor(
    Trip trip,
    MemberAccess access,
    String organizerUid,
  ) async {
    if (access == MemberAccess.vote && trip.inviteCode != null) {
      return trip.inviteCode!;
    }
    final existing = trip.accessCodes[access.name];
    if (existing != null) return existing;
    final code = generateInviteCode();
    final batch = _db.raw.batch()
      ..set(
        _db.inviteCodes.doc(code),
        InviteCode(
          code: code,
          tripId: trip.id,
          createdBy: organizerUid,
          access: access,
        ),
      )
      ..update(_db.raw.doc('${Col.trips}/${trip.id}'), {
        'accessCodes.${access.name}': code,
      });
    await batch.commit();
    return code;
  }

  /// Recomputes the group's merged tastes and conflicts from every member's
  /// tastes (via the planner's `mergeTastes`), plus the shared languages from
  /// members' public profiles. Any member may call it (rules allow it).
  Future<void> mergeTastes(
    String tripId,
    ({List<String> merged, List<String> conflicts}) Function(List<List<String>>)
    merge,
  ) async {
    final members = (await _db.members(tripId).get()).docs
        .map((d) => d.data())
        .toList();
    final result = merge([for (final m in members) m.tastes]);
    final profiles = await Future.wait(
      members.map((m) => _db.publicProfile(m.uid).get()),
    );
    final languages = <String>{
      for (final p in profiles) ...?p.data()?.languages,
    }.toList();
    await _db.trip(tripId).update({
      'mergedTastes': result.merged,
      'tasteConflicts': result.conflicts,
      'languages': languages,
    });
  }

  /// A non-organizer member leaves the trip.
  Future<void> leaveTrip(String tripId, String uid) {
    final batch = _db.raw.batch()
      ..update(_db.raw.doc('${Col.trips}/$tripId'), {
        'memberIds': FieldValue.arrayRemove([uid]),
      })
      ..delete(_db.members(tripId).doc(uid));
    return batch.commit();
  }

  /// Organizer: visibility and join limits (Phase 3 settings sheet).
  Future<void> updateSettings(
    String tripId, {
    TripVisibility? visibility,
    JoinLimits? joinLimits,
    String? title,
  }) => _db.trip(tripId).update({
    if (visibility != null) 'visibility': visibility.name,
    if (joinLimits != null) 'joinLimits': joinLimits.toMap(),
    'title': ?title,
  });

  Future<void> setMeetingPoint(String tripId, MeetingPoint point) =>
      _db.trip(tripId).update({'meetingPoint': point.toMap()});

  static const _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // no 0/O/1/I

  /// Extracts an invite code from a bare code or an `egyptory://invite/CODE`
  /// link (QR content). Returns null if none is found.
  static String? parseInviteCode(String raw) {
    final match = RegExp(r'([A-HJ-NP-Z2-9]{6})\s*$')
        .firstMatch(raw.trim().toUpperCase());
    return match?.group(1);
  }

  static String generateInviteCode([Random? rng]) {
    final r = rng ?? Random.secure();
    return List.generate(
      6,
      (_) => _codeAlphabet[r.nextInt(_codeAlphabet.length)],
    ).join();
  }
}
