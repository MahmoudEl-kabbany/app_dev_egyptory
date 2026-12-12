#!/usr/bin/env node
/**
 * Finds sub-element documents in the Firestore EMULATOR that are no longer in
 * the seed (seed.js only adds and overwrites, it never deletes).
 *
 * For every place in seed/places_*.json, lists places/<placeId>/subElements in
 * the database; a document whose id is not in that place's seed subElements is
 * stale.
 *
 *   node seed/prune_stale_subelements.js           # dry run: prints stale paths
 *   node seed/prune_stale_subelements.js --apply   # deletes exactly those
 *
 * Emulator only: refuses to run unless FIRESTORE_EMULATOR_HOST is set.
 * Never touches places or any other collection.
 * Options: --project <id>  default: egyptory-d3510 (same as seed.js)
 */
const fs = require("fs");
const path = require("path");
const { createRequire } = require("module");

if (!process.env.FIRESTORE_EMULATOR_HOST) {
  console.error("FIRESTORE_EMULATOR_HOST is not set. This script only runs against the emulator. Refusing to run.");
  process.exit(1);
}

// firebase-admin is installed in functions/; load it from there.
const requireFromFunctions = createRequire(path.join(__dirname, "..", "functions", "package.json"));
const { initializeApp } = requireFromFunctions("firebase-admin/app");
const { getFirestore } = requireFromFunctions("firebase-admin/firestore");

const args = process.argv.slice(2);
const apply = args.includes("--apply");
const projectIdx = args.indexOf("--project");
const projectId = projectIdx >= 0 && args[projectIdx + 1] ? args[projectIdx + 1] : "egyptory-d3510";

initializeApp({ projectId });
const db = getFirestore();

const seedFiles = fs.readdirSync(__dirname).filter((f) => f.startsWith("places_") && f.endsWith(".json")); // every places_*.json, like seed.js

async function main() {
  console.log(`${apply ? "APPLY" : "DRY RUN"} against emulator ${process.env.FIRESTORE_EMULATOR_HOST}, project ${projectId}`);

  const places = seedFiles.flatMap((f) => JSON.parse(fs.readFileSync(path.join(__dirname, f), "utf8")).places);

  const stale = [];
  let checked = 0;
  for (const p of places) {
    const keep = new Set((p.subElements || []).map((s) => s.id));
    const refs = await db.collection(`places/${p.id}/subElements`).listDocuments();
    checked += refs.length;
    for (const ref of refs) if (!keep.has(ref.id)) stale.push(ref);
  }

  for (const ref of stale) console.log(`  stale: ${ref.path}`);

  if (apply) {
    for (const ref of stale) await ref.delete();
  }

  console.log(
    `Places in seed: ${places.length}. Sub-element docs in database: ${checked}. ` +
      `Stale: ${stale.length}. ${apply ? `Deleted: ${stale.length}.` : "Nothing deleted (dry run; add --apply to delete)."}`
  );
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
