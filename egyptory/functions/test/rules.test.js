/**
 * Firestore security rules tests. Run with:
 *   npm run test:rules        (starts the Firestore emulator, runs, stops)
 *
 * Add a test whenever you change your section of firestore.rules.
 */
const { test, before, after, beforeEach } = require("node:test");
const assert = require("node:assert/strict");
const fs = require("fs");
const path = require("path");
const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require("@firebase/rules-unit-testing");
const {
  doc, getDoc, setDoc, updateDoc, deleteDoc, writeBatch, collection, getDocs, query, where, arrayUnion, arrayRemove,
} = require("firebase/firestore");

let env;
const [host, port] = (process.env.FIRESTORE_EMULATOR_HOST || "127.0.0.1:8085").split(":");

before(async () => {
  env = await initializeTestEnvironment({
    projectId: "demo-egyptory-rules",
    firestore: {
      host,
      port: Number(port),
      rules: fs.readFileSync(path.join(__dirname, "..", "..", "firestore.rules"), "utf8"),
    },
  });
});
after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

const as = (uid) => env.authenticatedContext(uid).firestore();
const anon = () => env.unauthenticatedContext().firestore();
const seed = (fn) => env.withSecurityRulesDisabled((ctx) => fn(ctx.firestore()));

/** Mirrors TripRepository.createTrip: trip + organizer member + day + invite code in one batch. */
async function createTrip(db, uid, tripId = "t1", code = "ABC234") {
  const b = writeBatch(db);
  b.set(doc(db, `trips/${tripId}`), {
    cityId: "luxor", title: "Luxor", organizerId: uid, memberIds: [uid],
    status: "planning", visibility: "public", inviteCode: code,
  });
  b.set(doc(db, `trips/${tripId}/members/${uid}`), { access: "organizer", tastes: [] });
  b.set(doc(db, `trips/${tripId}/days/0`), { index: 0 });
  b.set(doc(db, `inviteCodes/${code}`), { tripId, createdBy: uid, access: "vote" });
  return b.commit();
}

// ---------------- accounts ---------------------------------------------------
test("users: only the owner reads the private profile", async () => {
  await seed((db) => setDoc(doc(db, "users/alice"), { displayName: "Alice", role: "traveler" }));
  await assertSucceeds(getDoc(doc(as("alice"), "users/alice")));
  await assertFails(getDoc(doc(as("bob"), "users/alice")));
  await assertFails(getDoc(doc(anon(), "users/alice")));
});

test("users: role cannot be changed by the client", async () => {
  await seed((db) => setDoc(doc(db, "users/alice"), { displayName: "Alice", role: "traveler" }));
  await assertFails(updateDoc(doc(as("alice"), "users/alice"), { role: "restaurantOwner" }));
  await assertSucceeds(updateDoc(doc(as("alice"), "users/alice"), { displayName: "Ali" }));
});

test("publicProfiles: readable by others, rating not writable by owner", async () => {
  await assertSucceeds(setDoc(doc(as("alice"), "publicProfiles/alice"), { displayName: "Alice" }));
  await assertSucceeds(getDoc(doc(as("bob"), "publicProfiles/alice")));
  await assertFails(updateDoc(doc(as("alice"), "publicProfiles/alice"), { tripMateRating: { avg: 5, count: 99 } }));
});

// ---------------- trips -------------------------------------------------------
test("trips: organizer creates a trip with member, day and invite code in one batch", async () => {
  await assertSucceeds(createTrip(as("alice"), "alice"));
});

test("trips: cannot create a trip for someone else", async () => {
  await assertFails(setDoc(doc(as("bob"), "trips/x"), {
    organizerId: "alice", memberIds: ["alice"], status: "planning",
  }));
});

test("trips: join with a valid invite code (self-join batch)", async () => {
  await createTrip(as("alice"), "alice");
  const db = as("bob");
  const b = writeBatch(db);
  b.set(doc(db, "trips/t1/members/bob"), { access: "vote", tastes: [], inviteCode: "ABC234" });
  b.update(doc(db, "trips/t1"), { memberIds: arrayUnion("bob") });
  await assertSucceeds(b.commit());
});

test("trips: wrong invite code or elevated access is rejected", async () => {
  await createTrip(as("alice"), "alice");
  await seed((db) => setDoc(doc(db, "inviteCodes/OTHER9"), { tripId: "t2", createdBy: "x", access: "vote" }));
  const db = as("bob");
  const wrongCode = writeBatch(db);
  wrongCode.set(doc(db, "trips/t1/members/bob"), { access: "vote", inviteCode: "OTHER9" });
  wrongCode.update(doc(db, "trips/t1"), { memberIds: arrayUnion("bob") });
  await assertFails(wrongCode.commit());

  const elevated = writeBatch(db);
  elevated.set(doc(db, "trips/t1/members/bob"), { access: "edit", inviteCode: "ABC234" });
  elevated.update(doc(db, "trips/t1"), { memberIds: arrayUnion("bob") });
  await assertFails(elevated.commit());
});

test("trips: invite codes can be fetched one by one but never listed", async () => {
  await createTrip(as("alice"), "alice");
  await assertSucceeds(getDoc(doc(as("bob"), "inviteCodes/ABC234")));
  await assertFails(getDocs(collection(as("bob"), "inviteCodes")));
});

test("trips: only the organizer can lock; non-members can't edit stops", async () => {
  await createTrip(as("alice"), "alice");
  await assertFails(updateDoc(doc(as("bob"), "trips/t1"), { status: "locked" }));
  await assertFails(setDoc(doc(as("bob"), "trips/t1/stops/s1"), { dayIndex: 0, order: 0, placeId: "p" }));
  await assertSucceeds(setDoc(doc(as("alice"), "trips/t1/stops/s1"), { dayIndex: 0, order: 0, placeId: "p" }));
  await assertSucceeds(updateDoc(doc(as("alice"), "trips/t1"), { status: "locked" }));
  // after lock, even the organizer can't edit stops
  await assertFails(setDoc(doc(as("alice"), "trips/t1/stops/s2"), { dayIndex: 0, order: 1, placeId: "q" }));
});

test("trips: members query 'my trips' and public plans", async () => {
  await createTrip(as("alice"), "alice");
  await assertSucceeds(getDocs(query(collection(as("alice"), "trips"), where("memberIds", "array-contains", "alice"))));
  await assertSucceeds(getDocs(query(collection(as("bob"), "trips"), where("visibility", "==", "public"))));
  await assertFails(getDocs(collection(as("bob"), "trips")));
});

test("joinRequests: blocked users cannot request; organizer decides", async () => {
  await createTrip(as("alice"), "alice");
  await seed((db) => setDoc(doc(db, "blocks/alice_mallory"), { blockerId: "alice", blockedId: "mallory" }));
  await assertFails(setDoc(doc(as("mallory"), "trips/t1/joinRequests/mallory"), { requesterId: "mallory", status: "pending" }));
  await seed((db) => setDoc(doc(db, "blocks/bob_alice"), { blockerId: "bob", blockedId: "alice" }));
  await assertFails(setDoc(doc(as("bob"), "trips/t1/joinRequests/bob"), { requesterId: "bob", status: "pending" }));
  await seed((db) => deleteDoc(doc(db, "blocks/bob_alice")));
  await assertSucceeds(setDoc(doc(as("bob"), "trips/t1/joinRequests/bob"), { requesterId: "bob", status: "pending" }));
  await assertFails(updateDoc(doc(as("bob"), "trips/t1/joinRequests/bob"), { status: "accepted" }));
  await seed((db) => setDoc(doc(db, "blocks/alice_bob"), { blockerId: "alice", blockedId: "bob" }));
  await assertFails(updateDoc(doc(as("alice"), "trips/t1/joinRequests/bob"), { status: "accepted" }));
  await seed((db) => deleteDoc(doc(db, "blocks/alice_bob")));
  await assertSucceeds(updateDoc(doc(as("alice"), "trips/t1/joinRequests/bob"), { status: "accepted" }));
  await assertSucceeds(setDoc(doc(as("charlie"), "trips/t1/joinRequests/charlie"), { requesterId: "charlie", status: "pending" }));
  await seed((db) => setDoc(doc(db, "blocks/charlie_alice"), { blockerId: "charlie", blockedId: "alice" }));
  await assertFails(updateDoc(doc(as("alice"), "trips/t1/joinRequests/charlie"), { status: "accepted" }));
});

test("votes: one per user per stop, only members", async () => {
  await createTrip(as("alice"), "alice");
  await assertSucceeds(setDoc(doc(as("alice"), "trips/t1/votes/s1_alice"), { stopId: "s1", uid: "alice", type: "boost" }));
  await assertFails(setDoc(doc(as("alice"), "trips/t1/votes/s1_bob"), { stopId: "s1", uid: "bob", type: "boost" }));
  await assertFails(setDoc(doc(as("bob"), "trips/t1/votes/s1_bob"), { stopId: "s1", uid: "bob", type: "veto" }));
});

/** B joins t1 with the default vote code. */
async function joinAsBob() {
  const db = as("bob");
  const b = writeBatch(db);
  b.set(doc(db, "trips/t1/members/bob"), { access: "vote", tastes: ["street-food"], inviteCode: "ABC234" });
  b.update(doc(db, "trips/t1"), { memberIds: arrayUnion("bob") });
  return b.commit();
}

test("trips: any member (vote access) can merge tastes; non-members can't", async () => {
  await createTrip(as("alice"), "alice");
  await joinAsBob();
  await assertSucceeds(updateDoc(doc(as("bob"), "trips/t1"),
    { mergedTastes: ["sunsets", "street-food"], tasteConflicts: [], languages: ["en"] }));
  await assertFails(updateDoc(doc(as("bob"), "trips/t1"), { title: "Hijacked" }));
  await assertFails(updateDoc(doc(as("eve"), "trips/t1"), { mergedTastes: ["x"] }));
});

test("trips: a member can leave by removing only themselves", async () => {
  await createTrip(as("alice"), "alice");
  await joinAsBob();
  await assertFails(updateDoc(doc(as("bob"), "trips/t1"), { memberIds: arrayRemove("alice") }));
  const db = as("bob");
  const b = writeBatch(db);
  b.update(doc(db, "trips/t1"), { memberIds: arrayRemove("bob") });
  b.delete(doc(db, "trips/t1/members/bob"));
  await assertSucceeds(b.commit());
});

test("trips: anyone signed in can preview stops of a PUBLIC trip, not a private one", async () => {
  await createTrip(as("alice"), "alice"); // public
  await seed((db) => setDoc(doc(db, "trips/t1/stops/s1"), { dayIndex: 0, order: 0, placeId: "p" }));
  await assertSucceeds(getDocs(collection(as("bob"), "trips/t1/stops")));
  await assertFails(getDocs(collection(as("bob"), "trips/t1/members")));
  await seed((db) => updateDoc(doc(db, "trips/t1"), { visibility: "private" }));
  await assertFails(getDocs(collection(as("bob"), "trips/t1/stops")));
});

test("joinRequests: organizer accepts in one batch (request + member with tastes + memberIds); requester can cancel", async () => {
  await createTrip(as("alice"), "alice"); // public
  await assertSucceeds(setDoc(doc(as("bob"), "trips/t1/joinRequests/bob"),
    { requesterId: "bob", status: "pending", tastes: ["bazaars"], matchScore: 0.8 }));
  await assertFails(getDoc(doc(as("eve"), "trips/t1/joinRequests/bob")));

  const db = as("alice");
  const b = writeBatch(db);
  b.update(doc(db, "trips/t1/joinRequests/bob"), { status: "accepted", decidedAt: new Date() });
  b.set(doc(db, "trips/t1/members/bob"), { access: "vote", tastes: ["bazaars"] });
  b.update(doc(db, "trips/t1"), { memberIds: arrayUnion("bob") });
  await assertSucceeds(b.commit());

  await assertSucceeds(setDoc(doc(as("eve"), "trips/t1/joinRequests/eve"), { requesterId: "eve", status: "pending" }));
  await assertFails(deleteDoc(doc(as("bob"), "trips/t1/joinRequests/eve")));
  await assertSucceeds(deleteDoc(doc(as("eve"), "trips/t1/joinRequests/eve")));
});

test("meeting point: any member sets it and shares only their own location", async () => {
  await createTrip(as("alice"), "alice");
  await joinAsBob();
  const point = { location: { lat: 25.7, lng: 32.6 }, label: "Karnak", setBy: "bob", placeId: "karnak" };
  await assertSucceeds(updateDoc(doc(as("bob"), "trips/t1"), { meetingPoint: point }));
  await assertFails(updateDoc(doc(as("eve"), "trips/t1"), { meetingPoint: point }));
  await assertSucceeds(updateDoc(doc(as("bob"), "trips/t1/members/bob"),
    { sharingLocation: true, location: { lat: 25.7, lng: 32.6 }, simulated: true }));
  await assertFails(updateDoc(doc(as("bob"), "trips/t1/members/alice"), { sharingLocation: true }));
  await assertFails(updateDoc(doc(as("bob"), "trips/t1/members/bob"), { access: "edit" }));
});

test("photos: members upload; visibility decides who reads; only the owner edits; reports are write-only", async () => {
  await createTrip(as("alice"), "alice");
  await joinAsBob();
  const photo = (owner, visibility) => ({
    ownerId: owner, tripId: "t1", storagePath: "x", visibility, tripMemberIds: ["alice", "bob"],
    hidden: false, reportCount: 0,
  });
  await assertSucceeds(setDoc(doc(as("alice"), "photos/p1"), photo("alice", "group")));
  await assertSucceeds(setDoc(doc(as("alice"), "photos/p2"), photo("alice", "onlyMe")));
  await assertFails(setDoc(doc(as("eve"), "photos/p3"), photo("eve", "group"))); // not a member
  await assertFails(setDoc(doc(as("bob"), "photos/p4"), { ...photo("bob", "group"), hidden: true }));

  await assertSucceeds(getDoc(doc(as("bob"), "photos/p1")));
  await assertFails(getDoc(doc(as("bob"), "photos/p2")));
  await assertFails(getDoc(doc(as("eve"), "photos/p1")));
  // the album's group query matches the rules
  await assertSucceeds(getDocs(query(collection(as("bob"), "photos"),
    where("tripId", "==", "t1"), where("tripMemberIds", "array-contains", "bob"),
    where("hidden", "==", false), where("visibility", "in", ["group", "everyone"]))));

  await assertFails(updateDoc(doc(as("bob"), "photos/p1"), { visibility: "everyone" }));
  await assertFails(updateDoc(doc(as("alice"), "photos/p1"), { hidden: true }));
  await assertSucceeds(updateDoc(doc(as("alice"), "photos/p1"), { visibility: "everyone" }));
  const report = { reporterId: "bob", targetType: "photo", targetId: "p1", reason: "spam" };
  await assertSucceeds(setDoc(doc(as("bob"), "reports/bob_p1"), report));
  await assertFails(setDoc(doc(as("bob"), "reports/bob_p1"), { ...report, reason: "privacy" }));
  await assertFails(setDoc(doc(as("bob"), "reports/r1"), { ...report, targetId: "p2" }));
  await assertFails(getDoc(doc(as("bob"), "reports/bob_p1")));
  await assertSucceeds(deleteDoc(doc(as("alice"), "photos/p1")));
});

test("safety: reports are valid, write-only, and internal moderation markers are private", async () => {
  const report = { reporterId: "bob", targetType: "user", targetId: "alice", reason: "inappropriate" };
  await assertSucceeds(setDoc(doc(as("bob"), "reports/bob_alice"), report));
  await assertFails(getDoc(doc(as("bob"), "reports/bob_alice")));
  await assertFails(setDoc(doc(as("bob"), "reports/bad"), { ...report, targetType: "trip" }));
  await assertFails(setDoc(doc(as("bob"), "reports/long"), { ...report, reason: "x".repeat(101) }));
  await assertFails(setDoc(doc(as("bob"), "moderationEvents/photo_bob_photo"), { targetId: "photo" }));
  await assertFails(getDoc(doc(as("bob"), "moderationEvents/photo_bob_photo")));

  await assertFails(setDoc(doc(as("bob"), "blocks/bob_bob"), { blockerId: "bob", blockedId: "bob" }));
  await assertFails(setDoc(doc(as("bob"), "blocks/bob_alice"), { blockerId: "alice", blockedId: "alice" }));
});

test("trips: organizer can add invite codes for other access levels", async () => {
  await createTrip(as("alice"), "alice");
  await assertSucceeds(setDoc(doc(as("alice"), "inviteCodes/EDIT77"), { tripId: "t1", createdBy: "alice", access: "edit" }));
  await assertFails(setDoc(doc(as("bob"), "inviteCodes/EVIL77"), { tripId: "t1", createdBy: "bob", access: "edit" }));
});

// ---------------- reviews / tips / check-ins ----------------------------------
test("reviews: require a verified check-in", async () => {
  const review = { authorId: "bob", targetType: "place", targetId: "karnak", rating: 5, text: "Wow", hidden: false, tripId: null };
  await assertFails(setDoc(doc(as("bob"), "reviews/r1"), review));
  await seed((db) => setDoc(doc(db, "checkIns/bob_karnak"), { uid: "bob", placeId: "karnak", verified: true }));
  await assertSucceeds(setDoc(doc(as("bob"), "reviews/r1"), review));
  await seed((db) => setDoc(doc(db, "reviews/hidden"), { authorId: "bob", hidden: true }));
  await assertFails(getDoc(doc(as("alice"), "reviews/hidden")));
  await assertSucceeds(getDoc(doc(as("bob"), "reviews/hidden")));
});

test("tips: the Local badge must match the author's home city", async () => {
  await seed((db) => setDoc(doc(db, "users/bob"), { role: "traveler", homeCityId: "luxor" }));
  await seed((db) => setDoc(doc(db, "places/p"), { cityId: "luxor" }));
  await assertSucceeds(setDoc(doc(as("bob"), "tips/t1"), { authorId: "bob", cityId: "luxor", placeId: "p", text: "x", isLocal: true, hidden: false }));
  await assertFails(setDoc(doc(as("bob"), "tips/t2"), { authorId: "bob", cityId: "cairo", placeId: "p", text: "x", isLocal: true, hidden: false }));
});

test("places are read-only for clients", async () => {
  await assertFails(setDoc(doc(as("alice"), "places/x"), { nameEn: "Fake" }));
});

test("aiUsage: daily snap counter can only go up by one, max 20", async () => {
  await assertSucceeds(setDoc(doc(as("alice"), "aiUsage/alice_20261203"), { count: 1 }));
  await assertSucceeds(updateDoc(doc(as("alice"), "aiUsage/alice_20261203"), { count: 2 }));
  await assertFails(updateDoc(doc(as("alice"), "aiUsage/alice_20261203"), { count: 10 }));
  await assertFails(setDoc(doc(as("bob"), "aiUsage/alice_20261204"), { count: 1 }));
});

test("check-ins and history: server writes only, history private", async () => {
  await assertFails(setDoc(doc(as("bob"), "checkIns/bob_karnak"), {uid: "bob", placeId: "karnak", verified: true}));
  await seed((db) => setDoc(doc(db, "users/bob/visits/v1"), {uid: "bob", placeId: "karnak"}));
  await assertSucceeds(getDoc(doc(as("bob"), "users/bob/visits/v1")));
  await assertFails(getDoc(doc(as("alice"), "users/bob/visits/v1")));
  await assertFails(setDoc(doc(as("bob"), "users/bob/visits/v2"), {uid: "bob"}));
});

test("feedback: trip reviews and reserved IDs require the server", async () => {
  await seed(async (db) => {
    await setDoc(doc(db, "trips/t1"), {status: "completed", cityId: "luxor", memberIds: ["bob", "alice"]});
    await setDoc(doc(db, "checkIns/bob_karnak"), {uid: "bob", placeId: "karnak", verified: true});
  });
  const row = {authorId: "bob", targetType: "place", targetId: "karnak", rating: 5, text: "Good", hidden: false};
  await assertFails(setDoc(doc(as("bob"), "reviews/auto"), {...row, tripId: "t1"}));
  await assertFails(setDoc(doc(as("bob"), "reviews/feedback_fake"), row));
  await assertSucceeds(getDoc(doc(as("bob"), "reviews/new-draft")));
});

test("tips: reject a mismatched city and hide moderated tips from others", async () => {
  await seed(async (db) => {
    await setDoc(doc(db, "users/bob"), {homeCityId: "luxor"});
    await setDoc(doc(db, "places/p"), {cityId: "cairo"});
    await setDoc(doc(db, "tips/hidden"), {authorId: "bob", hidden: true});
  });
  await assertFails(setDoc(doc(as("bob"), "tips/forged"), {authorId: "bob", placeId: "p", cityId: "luxor", text: "x", isLocal: true, hidden: false}));
  await assertFails(getDoc(doc(as("alice"), "tips/hidden")));
  await assertSucceeds(getDoc(doc(as("bob"), "tips/hidden")));
});

test("premium: only the account owner can change their own entitlement", async () => {
  await seed(async (db) => {
    await setDoc(doc(db, "users/alice"), {role: "traveler", isPremium: false, visibility: {age: false}});
    await setDoc(doc(db, "users/bob"), {role: "traveler", isPremium: false});
  });
  await assertSucceeds(updateDoc(doc(as("alice"), "users/alice"), {isPremium: true}));
  await assertFails(updateDoc(doc(as("bob"), "users/alice"), {isPremium: true}));
  await assertFails(updateDoc(doc(as("alice"), "users/alice"), {isPremium: false, role: "restaurantOwner"}));
  assert.equal((await getDoc(doc(as("alice"), "users/alice"))).get("visibility.age"), false);
});

test("restaurants: owner can create stable listings but cannot forge protected fields", async () => {
  await seed(async (db) => {
    await setDoc(doc(db, "users/owner"), {role: "restaurantOwner"});
    await setDoc(doc(db, "users/traveler"), {role: "traveler"});
    await setDoc(doc(db, "restaurants/owned"), {
      ownerId: "owner", placeId: "luxor-nile-terrace", cityId: "luxor", name: "Nile Terrace",
    });
  });
  const listing = {
    ownerId: "owner", placeId: "restaurant-new-one", cityId: "luxor", name: "Cafe",
    nameEn: "Cafe", nameAr: "مقهى", avgVisitMin: 75, tags: [], familyFriendly: false,
  };
  await assertSucceeds(setDoc(doc(as("owner"), "restaurants/new-one"), listing));
  await assertFails(setDoc(doc(as("traveler"), "restaurants/other"), {...listing, ownerId: "traveler", placeId: "restaurant-other"}));
  await assertFails(setDoc(doc(as("owner"), "restaurants/forged"), {...listing, placeId: "restaurant-forged", pageTaps: 500}));
  await assertFails(updateDoc(doc(as("owner"), "restaurants/owned"), {featuredUntil: new Date()}));
  await assertFails(updateDoc(doc(as("owner"), "restaurants/owned"), {ownerId: "traveler"}));
  await assertFails(updateDoc(doc(as("owner"), "restaurants/owned"), {placeId: "restaurant-owned"}));
  await assertFails(setDoc(doc(as("owner"), "places/restaurant-new-one"), {nameEn: "Client write"}));
  await assertFails(setDoc(doc(as("owner"), "restaurants/owned/featuringRequests/f1"), {
    ownerId: "owner", periodDays: 7, slots: ["lunch"], familyTrips: false, status: "pending",
  }));
  await assertFails(setDoc(doc(as("owner"), "restaurantPlanMarkers/x"), {tripId: "t"}));
  await assertFails(setDoc(doc(as("owner"), "restaurantPageTapMarkers/x"), {viewerId: "owner"}));
});

test("family trip audience belongs to the organizer and is not a premium flag", async () => {
  await createTrip(as("alice"), "alice");
  await seed(async (db) => {
    await updateDoc(doc(db, "trips/t1"), {memberIds: ["alice", "bob"]});
    await setDoc(doc(db, "trips/t1/members/bob"), {access: "edit", tastes: []});
  });
  await assertSucceeds(updateDoc(doc(as("alice"), "trips/t1"), {isFamilyTrip: true}));
  await assertFails(updateDoc(doc(as("bob"), "trips/t1"), {isFamilyTrip: false}));
  await assertFails(updateDoc(doc(as("alice"), "trips/t1"), {isFamilyTrip: "premium"}));
});
