import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/models.dart';
import 'firestore_paths.dart';

/// Typed Firestore references for every collection. Get it with
/// `context.read<Db>()` and use it in your repositories:
///
/// ```dart
/// final trip = await db.trip(tripId).get();       // DocumentSnapshot<Trip>
/// db.stops(tripId).orderBy('order').snapshots();  // Stream<QuerySnapshot<Stop>>
/// ```
///
/// Writes through a typed ref call the model's `toMap()`. For partial updates
/// use `ref.update({...})` with field names, or `db.raw` for anything exotic.
class Db {
  Db(this.raw);

  final FirebaseFirestore raw;

  CollectionReference<T> _col<T>(
    String path,
    T Function(DocumentSnapshot<Map<String, dynamic>>) from,
    Map<String, dynamic> Function(T) to,
  ) =>
      raw.collection(path).withConverter<T>(
            fromFirestore: (snap, _) => from(snap),
            toFirestore: (value, _) => to(value),
          );

  // ---- Accounts --------------------------------------------------------------
  CollectionReference<AppUser> get users => _col(Col.users, AppUser.fromFirestore, (u) => u.toMap());
  DocumentReference<AppUser> user(String uid) => users.doc(uid);
  Future<AppUser?> readCommittedUser(String uid) =>
      raw.runTransaction<AppUser?>((tx) async => (await tx.get(user(uid))).data());

  CollectionReference<PublicProfile> get publicProfiles =>
      _col(Col.publicProfiles, PublicProfile.fromFirestore, (p) => p.toMap());
  DocumentReference<PublicProfile> publicProfile(String uid) => publicProfiles.doc(uid);

  // ---- Places ----------------------------------------------------------------
  CollectionReference<City> get cities => _col(Col.cities, City.fromFirestore, (c) => c.toMap());
  CollectionReference<Place> get places => _col(Col.places, Place.fromFirestore, (p) => p.toMap());
  DocumentReference<Place> place(String id) => places.doc(id);
  CollectionReference<SubElement> subElements(String placeId) =>
      _col('${Col.places}/$placeId/${Col.subElements}', SubElement.fromFirestore, (s) => s.toMap());

  // ---- Trips -----------------------------------------------------------------
  CollectionReference<Trip> get trips => _col(Col.trips, Trip.fromFirestore, (t) => t.toMap());
  DocumentReference<Trip> trip(String id) => trips.doc(id);
  CollectionReference<TripMember> members(String tripId) =>
      _col('${Col.trips}/$tripId/${Col.members}', TripMember.fromFirestore, (m) => m.toMap());
  CollectionReference<TripDay> days(String tripId) =>
      _col('${Col.trips}/$tripId/${Col.days}', TripDay.fromFirestore, (d) => d.toMap());
  CollectionReference<Stop> stops(String tripId) =>
      _col('${Col.trips}/$tripId/${Col.stops}', Stop.fromFirestore, (s) => s.toMap());
  CollectionReference<Vote> votes(String tripId) =>
      _col('${Col.trips}/$tripId/${Col.votes}', Vote.fromFirestore, (v) => v.toMap());
  CollectionReference<JoinRequest> joinRequests(String tripId) =>
      _col('${Col.trips}/$tripId/${Col.joinRequests}', JoinRequest.fromFirestore, (j) => j.toMap());
  CollectionReference<InviteCode> get inviteCodes =>
      _col(Col.inviteCodes, InviteCode.fromFirestore, (i) => i.toMap());
  CollectionReference<TripPhoto> get photos => _col(Col.photos, TripPhoto.fromFirestore, (p) => p.toMap());

  // ---- Reviews / restaurants / safety ---------------------------------------
  CollectionReference<Review> get reviews => _col(Col.reviews, Review.fromFirestore, (r) => r.toMap());
  CollectionReference<Tip> get tips => _col(Col.tips, Tip.fromFirestore, (t) => t.toMap());
  CollectionReference<Restaurant> get restaurants =>
      _col(Col.restaurants, Restaurant.fromFirestore, (r) => r.toMap());
  CollectionReference<FeaturingRequest> featuringRequests(String restaurantId) => _col(
        '${Col.restaurants}/$restaurantId/${Col.featuringRequests}',
        FeaturingRequest.fromFirestore,
        (f) => f.toMap(),
      );
  CollectionReference<CheckIn> visits(String uid) =>
      _col('${Col.users}/$uid/${Col.visits}', CheckIn.fromFirestore, (c) => c.toMap());
  CollectionReference<CheckIn> get checkIns => _col(Col.checkIns, CheckIn.fromFirestore, (c) => c.toMap());
  CollectionReference<Report> get reports => _col(Col.reports, Report.fromFirestore, (r) => r.toMap());
  CollectionReference<Block> get blocks => _col(Col.blocks, Block.fromFirestore, (b) => b.toMap());

  // ---- AI caches -------------------------------------------------------------
  CollectionReference<Narration> get narrations =>
      _col(Col.narrations, Narration.fromFirestore, (n) => n.toMap());
  CollectionReference<ReviewSummary> get reviewSummaries =>
      _col(Col.reviewSummaries, ReviewSummary.fromFirestore, (r) => r.toMap());
  CollectionReference<Map<String, dynamic>> get corrections => raw.collection(Col.corrections);
  CollectionReference<Map<String, dynamic>> get aiUsage => raw.collection(Col.aiUsage);
}
