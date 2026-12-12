const { before, after, test } = require("node:test");
const assert = require("node:assert/strict");
const { getFirestore } = require("firebase-admin/firestore");

const project = "demo-egyptory-moderation";
process.env.FIRESTORE_EMULATOR_HOST ||= "127.0.0.1:8085";
process.env.GCLOUD_PROJECT ||= project;
const { onReportCreated } = require("../lib/index.js");
const db = getFirestore();

before(async () => {
  await Promise.all([
    db.doc("photos/photo-under-review").set({ hidden: false, reportCount: 0 }),
    db.doc("reviews/review-under-review").set({
      targetType: "tripMate",
      targetId: "traveler",
      hidden: false,
      rating: 5,
    }),
    db.doc("tips/tip-under-review").set({ hidden: false, reportCount: 0 }),
  ]);
});

after(() => db.terminate());

for (const [type, targetId, collection] of [
  ["photo", "photo-under-review", "photos"],
  ["review", "review-under-review", "reviews"],
  ["tip", "tip-under-review", "tips"],
]) {
  test(`${type} is hidden after three distinct reports`, async () => {
    const target = db.doc(`${collection}/${targetId}`);
    for (let count = 1; count <= 3; count++) {
      const reportId = `reporter-${count}_${targetId}`;
      await db.doc(`reports/${reportId}`).set({
        reporterId: `reporter-${count}`,
        targetType: type,
        targetId,
        reason: "spam",
      });
      const reportRef = db.doc(`reports/${reportId}`);
      const event = { data: await reportRef.get(), params: { reportId } };
      await onReportCreated.run(event);
      if (count === 1) await onReportCreated.run(event);
      const updated = await target.get();
      assert.equal(updated.get("reportCount"), count);
      assert.equal(updated.get("hidden"), count >= 3);
    }

    const events = await db
      .collection("moderationEvents")
      .where("targetId", "==", targetId)
      .get();
    assert.equal(events.size, 3);
  });
}
