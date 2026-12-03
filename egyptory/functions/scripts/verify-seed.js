// Counts seeded docs in the emulator: `node scripts/verify-seed.js`
process.env.FIRESTORE_EMULATOR_HOST = process.env.FIRESTORE_EMULATOR_HOST || "127.0.0.1:8085";
const { initializeApp } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
initializeApp({ projectId: "egyptory-d3510" });
(async () => {
  const db = getFirestore();
  const [c, p, s] = await Promise.all([
    db.collection("cities").count().get(),
    db.collection("places").count().get(),
    db.collection("places/luxor-karnak/subElements").count().get(),
  ]);
  console.log(`cities=${c.data().count} places=${p.data().count} karnakSubElements=${s.data().count}`);
  if (c.data().count !== 27) process.exit(1);
})();
