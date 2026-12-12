#!/usr/bin/env node
/**
 * Seeds cities, places (+ subElements with fact cards) and the demo restaurant
 * from ../seed/*.json into Firestore.
 *
 *   # local emulator (recommended; start `firebase emulators:start` first)
 *   npm run seed:emulator
 *
 *   # real project: needs a service-account key (Firebase console →
 *   # Project settings → Service accounts → Generate key). NEVER commit it.
 *   set GOOGLE_APPLICATION_CREDENTIALS=C:\path\to\service-account.json
 *   npm run seed
 *
 * Options:  --owner <uid>   owner uid for the demo restaurant (default: demo-owner)
 *           --project <id>  default: egyptory-d3510
 *
 * Safe to re-run: documents are overwritten with the JSON content, but live
 * live Place ratings are preserved with merge. Campaigns start unfeatured and
 * analytics start at zero; only trusted functions update those fields.
 */
const fs = require("fs");
const path = require("path");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore, GeoPoint } = require("firebase-admin/firestore");

const args = process.argv.slice(2);
const arg = (name, def) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 && args[i + 1] ? args[i + 1] : def;
};
const useEmulator = args.includes("--emulator");
const projectId = arg("project", "egyptory-d3510");
const ownerUid = arg("owner", "demo-owner");

if (useEmulator && !process.env.FIRESTORE_EMULATOR_HOST) {
  process.env.FIRESTORE_EMULATOR_HOST = "127.0.0.1:8085";
}
initializeApp({ projectId });
const db = getFirestore();

const seedDir = path.join(__dirname, "..", "..", "seed");
const read = (f) => JSON.parse(fs.readFileSync(path.join(seedDir, f), "utf8"));
const geo = (p) => new GeoPoint(p.lat, p.lng);

async function commitInChunks(writes) {
  // Firestore batches are limited to 500 writes.
  for (let i = 0; i < writes.length; i += 400) {
    const batch = db.batch();
    writes.slice(i, i + 400).forEach((w) => w(batch));
    await batch.commit();
  }
}

async function main() {
  console.log(`Seeding ${useEmulator ? "EMULATOR " + process.env.FIRESTORE_EMULATOR_HOST : "PROJECT " + projectId}`);
  const writes = [];

  const { cities } = read("cities.json");
  for (const c of cities) {
    const { id, center, ...rest } = c;
    writes.push((b) => b.set(db.doc(`cities/${id}`), { ...rest, center: geo(center) }));
  }

  const placeFiles = fs.readdirSync(seedDir).filter((f) => f.startsWith("places_") && f.endsWith(".json"));
  let placeCount = 0;
  let subCount = 0;
  for (const file of placeFiles) {
    for (const p of read(file).places) {
      const { id, location, subElements = [], ...rest } = p;
      const { ratingAvg, ratingCount, ...withoutRatings } = rest; // keep live ratings
      writes.push((b) => b.set(db.doc(`places/${id}`), { ...withoutRatings, location: geo(location) }, { merge: true }));
      placeCount++;
      for (const s of subElements) {
        const { id: subId, ...subRest } = s;
        writes.push((b) => b.set(db.doc(`places/${id}/subElements/${subId}`), subRest));
        subCount++;
      }
    }
  }

  const { restaurants } = read("restaurants.json");
  for (const r of restaurants) {
    const { id, ...rest } = r;
    const { plansThisWeek, pageTaps, ratingAvg, ...listing } = rest;
    writes.push((b) => b.set(db.doc(`restaurants/${id}`), {
      ...listing,
      ownerId: ownerUid,
      plansThisWeek: 0,
      pageTaps: 0,
      ratingAvg: 0,
      featuredSlots: [],
      featuredForFamilyTrips: false,
      featuredUntil: null,
      pendingFeaturingRequestId: null,
      activeFeaturingRequestId: null,
    }, { merge: true }));
  }

  await commitInChunks(writes);
  console.log(`✔ ${cities.length} cities, ${placeCount} places, ${subCount} sub-elements, ${restaurants.length} restaurant(s)`);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
