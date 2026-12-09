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
 * e.g. amelie@demo.egyptory.test) and the password demo1234.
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

// firebase-admin is installed in functions/; load it from there.
const requireFromFunctions = createRequire(path.join(__dirname, "..", "functions", "package.json"));
const { initializeApp } = requireFromFunctions("firebase-admin/app");
const { getFirestore, Timestamp } = requireFromFunctions("firebase-admin/firestore");
const { getAuth } = requireFromFunctions("firebase-admin/auth");

const args = process.argv.slice(2);
const projectIdx = args.indexOf("--project");
const projectId = projectIdx >= 0 && args[projectIdx + 1] ? args[projectIdx + 1] : "egyptory-d3510";

initializeApp({ projectId });
const db = getFirestore();
const auth = getAuth();

const PASSWORD = "demo1234";
const read = (f) => JSON.parse(fs.readFileSync(path.join(__dirname, f), "utf8"));
const data = read("demo_data.json");

// Places from the main seed, for names and city ids (and to catch typos).
const places = {};
for (const f of fs.readdirSync(__dirname).filter((f) => f.startsWith("places_") && f.endsWith(".json"))) {
  for (const p of read(f).places) places[p.id] = p;
}
const place = (id) => {
  if (!places[id]) throw new Error(`Unknown placeId "${id}" in demo_data.json`);
  return places[id];
};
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
  for (const u of data.users) {
    await upsertAuthUser(u);
    const visibility = { gender: !!u.showGender, age: !!u.showAge, nationality: true, languages: true, homeCity: true };
    writes.push((b) =>
      b.set(db.doc(`users/${u.uid}`), {
        displayName: u.displayName,
        email: emailOf(u.uid),
        photoUrl: null,
        role: "traveler",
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
          role: "traveler",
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
        status: "planning",
        visibility: "public",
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

  await commitInChunks(writes);
  console.log(
    `✔ ${data.users.length} users, ${data.trips.length} public trips (${stopCount} stops), ${data.reviews.length} reviews, ${data.tips.length} tips`,
  );
  console.log(`  Sign in as any of them, e.g. ${emailOf(data.users[0].uid)} / ${PASSWORD}`);
}

main().catch((e) => {
  console.error(e.message || e);
  process.exit(1);
});
