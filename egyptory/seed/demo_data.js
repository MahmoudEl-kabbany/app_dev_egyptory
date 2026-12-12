#!/usr/bin/env node
/**
 * Loads demo users, public trips, reviews and tips from seed/demo_data.json
 * into the local EMULATORS, so Join a trip, matching and the nationality
 * review summaries have something to show. Run it after `npm run seed:emulator`
 * (it needs the places), every time the emulators restart:
 *
 *   node seed/demo_data.js
 *
 * Emulator only: it always talks to 127.0.0.1 (Firestore 8085, Auth 9099), or
 * to FIRESTORE_EMULATOR_HOST / FIREBASE_AUTH_EMULATOR_HOST if set. It never
 * touches a real project.
 *
 * Each demo account can sign in with its email (<name>@demo.egyptory.test,
 * e.g. amelie@demo.egyptory.test) and the password demo1234. The restaurant
 * owner is owner@demo.egyptory.test (it owns Nile Terrace).
 *
 * It also fills: Emily's check-ins (passport), her past Cairo trip with album
 * photos (uploaded to the Storage emulator from docs/demo_photos), join requests
 * on Omar's trip, restaurant reviews, and who is featured. Photo URLs use
 * DEMO_STORAGE_URL_HOST, default 10.0.2.2:9199 (the host an Android emulator
 * uses to reach this computer).
 *
 * Safe to re-run: every document has a fixed id and is overwritten. Trip
 * dates are counted from today, so the plans stay upcoming.
 * Options: --project <id>  default: egyptory-d3510 (same as seed.js)
 */
const fs = require("fs");
const path = require("path");
const { createRequire } = require("module");

process.env.FIRESTORE_EMULATOR_HOST ||= "127.0.0.1:8085";
process.env.FIREBASE_AUTH_EMULATOR_HOST ||= "127.0.0.1:9099";
process.env.FIREBASE_STORAGE_EMULATOR_HOST ||= "127.0.0.1:9199";
const BUCKET = "egyptory-d3510.firebasestorage.app";
const STORAGE_URL_HOST = process.env.DEMO_STORAGE_URL_HOST || "10.0.2.2:9199";

// firebase-admin is installed in functions/; load it from there.
const requireFromFunctions = createRequire(path.join(__dirname, "..", "functions", "package.json"));
const { initializeApp } = requireFromFunctions("firebase-admin/app");
const { getFirestore, Timestamp, GeoPoint } = requireFromFunctions("firebase-admin/firestore");
const { getAuth } = requireFromFunctions("firebase-admin/auth");
const { getStorage } = requireFromFunctions("firebase-admin/storage");

const args = process.argv.slice(2);
const projectIdx = args.indexOf("--project");
const projectId = projectIdx >= 0 && args[projectIdx + 1] ? args[projectIdx + 1] : "egyptory-d3510";

initializeApp({ projectId, storageBucket: BUCKET });
const db = getFirestore();
const auth = getAuth();

const PASSWORD = "demo1234";
const read = (f) => JSON.parse(fs.readFileSync(path.join(__dirname, f), "utf8"));
const data = read("demo_data.json");
const photoDir = path.join(__dirname, "..", "..", "docs", "demo_photos");

// Places from the main seed, for names and city ids (and to catch typos).
const places = {};
for (const f of fs.readdirSync(__dirname).filter((f) => f.startsWith("places_") && f.endsWith(".json"))) {
  for (const p of read(f).places) places[p.id] = p;
}
const place = (id) => {
  if (!places[id]) throw new Error(`Unknown placeId "${id}" in demo_data.json`);
  return places[id];
};
const restaurants = Object.fromEntries(read("restaurants.json").restaurants.map((r) => [r.id, r]));
const users = Object.fromEntries(data.users.map((u) => [u.uid, u]));
const user = (uid) => {
  if (!users[uid]) throw new Error(`Unknown user "${uid}" in demo_data.json`);
  return users[uid];
};

const today = new Date();
today.setHours(0, 0, 0, 0);
const daysFromToday = (n) => new Date(today.getTime() + n * 86400000);
const ts = (d) => Timestamp.fromDate(d);
const emailOf = (uid) => `${uid.replace(/^demo-/, "")}@demo.egyptory.test`;

async function upsertAuthUser(u) {
  const props = { email: emailOf(u.uid), password: PASSWORD, displayName: u.displayName, emailVerified: true };
  try {
    await auth.updateUser(u.uid, props);
  } catch (e) {
    if (e.code !== "auth/user-not-found") throw e;
    await auth.createUser({ uid: u.uid, ...props });
  }
  // setRole (a callable) normally does this after onboarding.
  await auth.setCustomUserClaims(u.uid, { role: u.role ?? "traveler" });
}

async function commitInChunks(writes) {
  // Firestore batches are limited to 500 writes.
  for (let i = 0; i < writes.length; i += 400) {
    const batch = db.batch();
    writes.slice(i, i + 400).forEach((w) => w(batch));
    await batch.commit();
  }
}

async function main() {
  console.log(`Demo data → EMULATOR Firestore ${process.env.FIRESTORE_EMULATOR_HOST}, Auth ${process.env.FIREBASE_AUTH_EMULATOR_HOST}`);
  const writes = [];

  // Users: auth account + private profile + public projection (same fields
  // and visibility rules as PublicProfile.projectionOf).
  const owner = {
    uid: data.owner.uid,
    displayName: data.owner.displayName,
    gender: "male",
    birthYear: 1980,
    nationality: "EG",
    languages: ["ar", "en"],
    homeCityId: "luxor",
    role: "restaurantOwner",
  };
  for (const u of [...data.users, owner]) {
    await upsertAuthUser(u);
    const visibility = { gender: !!u.showGender, age: !!u.showAge, nationality: true, languages: true, homeCity: true };
    writes.push((b) =>
      b.set(db.doc(`users/${u.uid}`), {
        displayName: u.displayName,
        email: emailOf(u.uid),
        photoUrl: null,
        role: u.role ?? "traveler",
        gender: u.gender,
        birthYear: u.birthYear,
        nationality: u.nationality,
        languages: u.languages,
        homeCityId: u.homeCityId,
        visibility,
        isPremium: false,
        fcmTokens: [],
        locale: "en",
        createdAt: ts(daysFromToday(-60)),
      }),
    );
    writes.push((b) =>
      b.set(
        db.doc(`publicProfiles/${u.uid}`),
        {
          displayName: u.displayName,
          photoUrl: null,
          role: u.role ?? "traveler",
          gender: visibility.gender ? u.gender : null,
          age: visibility.age ? today.getFullYear() - u.birthYear : null,
          nationality: u.nationality,
          languages: u.languages,
          homeCityId: u.homeCityId,
        },
        { merge: true }, // keep ratings/stats maintained by Cloud Functions
      ),
    );
  }

  // Public trips with members, days and stops.
  let stopCount = 0;
  let photoCount = 0;
  for (const t of data.trips) {
    const memberIds = t.members.map((m) => user(m.uid).uid);
    const mergedTastes = [...new Set(t.members.flatMap((m) => m.tastes))];
    const start = daysFromToday(t.startInDays);
    const tripRef = db.doc(`trips/${t.id}`);
    writes.push((b) =>
      b.set(tripRef, {
        cityId: t.cityId,
        title: t.title,
        startDate: ts(start),
        endDate: ts(daysFromToday(t.startInDays + t.dayCount - 1)),
        dayCount: t.dayCount,
        organizerId: memberIds[0],
        memberIds,
        status: t.status ?? "planning",
        visibility: t.visibility ?? "public",
        joinLimits: { gender: null, minAge: null, maxAge: null, maxMembers: null, ...t.joinLimits },
        inviteCode: null,
        accessCodes: {},
        mergedTastes,
        tasteConflicts: [],
        pace: t.pace,
        noFeatured: false,
        languages: t.languages,
        meetingPoint: null,
        createdAt: ts(daysFromToday(-3)),
      }),
    );
    t.members.forEach((m, i) =>
      writes.push((b) =>
        b.set(tripRef.collection("members").doc(m.uid), {
          access: i === 0 ? "organizer" : "edit",
          tastes: m.tastes,
          joinedAt: ts(daysFromToday(-3)),
          sharingLocation: false,
          location: null,
          locationUpdatedAt: null,
          simulated: false,
        }),
      ),
    );
    for (let d = 0; d < t.dayCount; d++) {
      writes.push((b) => b.set(tripRef.collection("days").doc(`${d}`), { index: d, date: ts(daysFromToday(t.startInDays + d)), title: null }));
    }
    const order = {};
    for (const s of t.stops) {
      const p = place(s.placeId);
      if (p.cityId !== t.cityId) throw new Error(`${s.placeId} is not in ${t.cityId} (trip ${t.id})`);
      order[s.day] = (order[s.day] ?? -1) + 1;
      const id = `d${s.day}-${order[s.day]}`;
      writes.push((b) =>
        b.set(tripRef.collection("stops").doc(id), {
          dayIndex: s.day,
          order: order[s.day],
          placeId: p.id,
          placeName: p.nameEn,
          startTime: s.startTime,
          durationMin: s.durationMin,
          walkMinFromPrev: null,
          proposedBy: "ai",
          isFeatured: false,
          boostCount: 0,
          vetoCount: 0,
          note: null,
          reason: s.reason,
        }),
      );
      stopCount++;
    }
    for (const [i, ph] of (t.photos ?? []).entries()) {
      const id = `demo-photo-${t.id.replace(/^demo-trip-/, "")}-${i + 1}`;
      const storagePath = `trips/${t.id}/photos/${id}.jpg`;
      const token = `demo-${id}`;
      await getStorage()
        .bucket()
        .file(storagePath)
        .save(fs.readFileSync(path.join(photoDir, ph.file)), {
          contentType: "image/jpeg",
          metadata: { contentType: "image/jpeg", metadata: { firebaseStorageDownloadTokens: token } },
        });
      const url = `http://${STORAGE_URL_HOST}/v0/b/${BUCKET}/o/${encodeURIComponent(storagePath)}?alt=media&token=${token}`;
      const pl = place(ph.placeId);
      writes.push((b) =>
        b.set(db.doc(`photos/${id}`), {
          ownerId: user(ph.owner).uid,
          tripId: t.id,
          placeId: pl.id,
          storagePath,
          url,
          visibility: ph.visibility,
          tripMemberIds: memberIds,
          caption: ph.caption,
          reportCount: 0,
          hidden: false,
          createdAt: ts(daysFromToday(t.startInDays + 1)),
        }),
      );
      photoCount++;
    }
  }

  // Reviews of places. Cloud Functions recompute each place's ratingAvg and
  // ratingCount when these are written.
  for (const r of data.reviews) {
    const a = user(r.author);
    const p = place(r.placeId);
    writes.push((b) =>
      b.set(db.doc(`reviews/demo-${r.placeId}-${a.uid.replace(/^demo-/, "")}`), {
        targetType: "place",
        targetId: p.id,
        cityId: p.cityId,
        authorId: a.uid,
        authorName: a.displayName,
        authorNationality: a.nationality,
        authorLanguage: r.lang,
        rating: r.rating,
        text: r.text,
        tripId: null,
        hidden: false,
        createdAt: ts(daysFromToday(-r.daysAgo)),
      }),
    );
  }

  // Tips. "Local" when the author's home city is the place's city.
  data.tips.forEach((t, i) => {
    const a = user(t.author);
    const p = place(t.placeId);
    writes.push((b) =>
      b.set(db.doc(`tips/demo-tip-${i + 1}`), {
        placeId: p.id,
        cityId: p.cityId,
        authorId: a.uid,
        authorName: a.displayName,
        text: t.text,
        isLocal: a.homeCityId === p.cityId,
        hidden: false,
        createdAt: ts(daysFromToday(-t.daysAgo)),
      }),
    );
  });

  // Reviews of restaurants (a Cloud Function recomputes the restaurant rating).
  for (const r of data.restaurantReviews) {
    const a = user(r.author);
    writes.push((b) =>
      b.set(db.doc(`reviews/demo-restaurant-${r.restaurantId}-${a.uid.replace(/^demo-/, "")}`), {
        targetType: "restaurant",
        targetId: r.restaurantId,
        cityId: restaurants[r.restaurantId].cityId,
        authorId: a.uid,
        authorName: a.displayName,
        authorNationality: a.nationality,
        authorLanguage: r.lang,
        rating: r.rating,
        text: r.text,
        tripId: null,
        hidden: false,
        createdAt: ts(daysFromToday(-r.daysAgo)),
      }),
    );
  }

  // Restaurants: one owner for Nile Terrace (the owner demo account), a
  // placeholder owner id for the rest, and one featured restaurant per city.
  for (const r of data.restaurantDemo) {
    const base = restaurants[r.id];
    if (!base) throw new Error(`Unknown restaurant "${r.id}" in demo_data.json`);
    const update = { ownerId: r.ownerId, pageTaps: r.pageTaps ?? 0 };
    if (r.featuredDays) {
      const requestId = `demo-feat-${r.id}`;
      update.featuredUntil = ts(daysFromToday(r.featuredDays));
      update.featuredSlots = r.slots;
      update.featuredForFamilyTrips = !!r.familyTrips;
      update.activeFeaturingRequestId = requestId;
      writes.push((b) =>
        b.set(db.doc(`restaurants/${r.id}/featuringRequests/${requestId}`), {
          ownerId: r.ownerId,
          periodDays: 30,
          slots: r.slots,
          familyTrips: !!r.familyTrips,
          status: "approved",
          createdAt: ts(daysFromToday(r.featuredDays - 30)),
        }),
      );
      writes.push((b) => b.set(db.doc(`places/${base.placeId}`), { featured: true }, { merge: true }));
    }
    writes.push((b) => b.set(db.doc(`restaurants/${r.id}`), update, { merge: true }));
  }

  // Emily's check-ins: a visit-history entry plus the marker the passport
  // function reads, and the unlocked cities on her public profile.
  const unlocked = {};
  for (const v of data.visits) {
    const p = place(v.placeId);
    const uid = user(v.user).uid;
    const visit = {
      uid,
      placeId: p.id,
      cityId: p.cityId,
      tripId: v.tripId,
      location: new GeoPoint(p.location.lat, p.location.lng),
      simulated: false,
      verified: true,
      createdAt: ts(daysFromToday(-v.daysAgo)),
    };
    (unlocked[uid] ??= new Set()).add(p.cityId);
    writes.push((b) => b.set(db.doc(`users/${uid}/visits/demo-visit-${p.id}`), visit));
    writes.push((b) => b.set(db.doc(`checkIns/${uid}_${p.id}`), { ...visit, historyStarted: true }));
  }
  for (const [uid, cities] of Object.entries(unlocked)) {
    writes.push((b) =>
      b.set(db.doc(`publicProfiles/${uid}`), { unlockedCityIds: [...cities], citiesExplored: cities.size }, { merge: true }),
    );
  }

  // Join requests, as saved by the Join a trip flow (score 0..1 and one reason).
  for (const j of data.joinRequests) {
    const uid = user(j.user).uid;
    writes.push((b) =>
      b.set(db.doc(`trips/${j.tripId}/joinRequests/${uid}`), {
        requesterId: uid,
        status: "pending",
        message: j.message,
        matchScore: j.matchScore,
        matchReason: j.matchReason,
        tastes: j.tastes,
        createdAt: ts(daysFromToday(-j.daysAgo)),
        decidedAt: null,
      }),
    );
  }

  await commitInChunks(writes);
  console.log(
    `✔ ${data.users.length} users + 1 owner, ${data.trips.length} trips (${stopCount} stops, ${photoCount} album photos), ` +
      `${data.reviews.length} place reviews, ${data.restaurantReviews.length} restaurant reviews, ${data.tips.length} tips, ` +
      `${data.visits.length} check-ins, ${data.joinRequests.length} join requests, ${data.restaurantDemo.length} restaurants updated`,
  );
  console.log(`  Sign in as any of them, e.g. ${emailOf(data.users[0].uid)} / ${PASSWORD}; restaurant owner: ${emailOf(owner.uid)}`);
}

main().catch((e) => {
  console.error(e.message || e);
  process.exit(1);
});
