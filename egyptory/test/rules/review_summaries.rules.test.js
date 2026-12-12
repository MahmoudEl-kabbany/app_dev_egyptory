/**
 * Firestore rules for the review-summary cache (reviewSummaries/{placeId_nationality_lang}),
 * which GeminiReviewSummaryService reads and writes. Run from egyptory/:
 *
 *   firebase emulators:exec --only firestore --project demo-egyptory-summaries "node --test test/rules/review_summaries.rules.test.js"
 *
 * (or, with the emulators already running: set FIRESTORE_EMULATOR_HOST=127.0.0.1:8085 and run
 *  `node --test test/rules/review_summaries.rules.test.js`).
 * Flutter's own `flutter test` does not run this file: it needs the emulator.
 */
const { test, before, after, beforeEach } = require("node:test");
const fs = require("fs");
const path = require("path");
const { createRequire } = require("module");

// The test libraries are installed in functions/.
const fromFunctions = createRequire(path.join(__dirname, "..", "..", "functions", "package.json"));
const { initializeTestEnvironment, assertSucceeds, assertFails } = fromFunctions("@firebase/rules-unit-testing");
const { doc, getDoc, setDoc, updateDoc, deleteDoc } = fromFunctions("firebase/firestore");

let env;
const [host, port] = (process.env.FIRESTORE_EMULATOR_HOST || "127.0.0.1:8085").split(":");

before(async () => {
  env = await initializeTestEnvironment({
    projectId: "demo-egyptory-summaries",
    firestore: { host, port: Number(port), rules: fs.readFileSync(path.join(__dirname, "..", "..", "firestore.rules"), "utf8") },
  });
});
after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

const as = (uid) => env.authenticatedContext(uid).firestore();
const anon = () => env.unauthenticatedContext().firestore();
const seed = (fn) => env.withSecurityRulesDisabled((ctx) => fn(ctx.firestore()));

const id = "luxor-karnak_FR_en";
// What ReviewSummary.toMap() writes.
const summary = (over = {}) => ({
  placeId: "luxor-karnak",
  nationality: "FR",
  lang: "en",
  text: "Visitors agree it is huge and best seen early.",
  reviewCount: 3,
  createdAt: new Date(),
  ...over,
});

test("a signed-in user can write a summary and read it back", async () => {
  await assertSucceeds(setDoc(doc(as("alice"), `reviewSummaries/${id}`), summary()));
  await assertSucceeds(getDoc(doc(as("bob"), `reviewSummaries/${id}`)));
});

test("a signed-in user can regenerate a summary when the review count changes", async () => {
  await seed((db) => setDoc(doc(db, `reviewSummaries/${id}`), summary()));
  await assertSucceeds(setDoc(doc(as("bob"), `reviewSummaries/${id}`), summary({ reviewCount: 4, text: "A new summary." })));
  await assertSucceeds(updateDoc(doc(as("bob"), `reviewSummaries/${id}`), { reviewCount: 5 }));
});

test("signed-out users can neither read nor write", async () => {
  await seed((db) => setDoc(doc(db, `reviewSummaries/${id}`), summary()));
  await assertFails(getDoc(doc(anon(), `reviewSummaries/${id}`)));
  await assertFails(setDoc(doc(anon(), `reviewSummaries/${id}`), summary({ reviewCount: 9 })));
  await assertFails(setDoc(doc(anon(), "reviewSummaries/luxor-karnak_DE_en"), summary({ nationality: "DE" })));
});

test("nobody can delete a summary", async () => {
  await seed((db) => setDoc(doc(db, `reviewSummaries/${id}`), summary()));
  await assertFails(deleteDoc(doc(as("alice"), `reviewSummaries/${id}`)));
  await assertFails(deleteDoc(doc(anon(), `reviewSummaries/${id}`)));
});
