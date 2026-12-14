/**
 * Trip push functions: who gets a push and when. Run with:
 *   npm run test:functions   (builds, starts Firestore + Functions emulators)
 *
 * The functions stamp the trip (lastPlanPushAt / lastVotePushAt) exactly
 * when they decide to push, so the stamps show their decisions without
 * sending real notifications (demo project, fake tokens).
 */
const { test, before } = require("node:test");
const assert = require("node:assert");
const { initializeApp } = require("firebase-admin/app");
const { stopActor } = require("../lib/actor.js");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");

initializeApp({ projectId: "demo-egyptory-push" });
const db = getFirestore();
const settle = () => new Promise((r) => setTimeout(r, 5000)); // let triggers run
const stamps = async (id) => {
  const t = (await db.doc(`trips/${id}`).get()).data();
  return { plan: !!t.lastPlanPushAt, votes: !!t.lastVotePushAt };
};

before(async () => {
  for (const u of ["a", "b"]) {
    await db.doc(`users/${u}`).set({ displayName: u, fcmTokens: [`fake-${u}`] });
    await db.doc(`publicProfiles/${u}`).set({ displayName: u, plansJoined: 0 });
  }
});

test("an organizer alone editing their plan doesn't use up the push window", async () => {
  await db.doc("trips/t1").set({ title: "T1", organizerId: "a", memberIds: ["a"] });
  await db.doc("trips/t1/stops/s1").set({ placeId: "p1", order: 0, dayIndex: 0, startTime: "09:00", editedBy: "a" });
  await settle();
  assert.deepStrictEqual(await stamps("t1"), { plan: false, votes: false });
});

test("with two members an edit pushes, and a vote right after still pushes", async () => {
  await db.doc("trips/t1").update({ memberIds: FieldValue.arrayUnion("b") });
  await db.doc("trips/t1/stops/s2").set({ placeId: "p2", order: 1, dayIndex: 0, startTime: "11:00", editedBy: "a" });
  await settle();
  assert.strictEqual((await stamps("t1")).plan, true);
  await db.doc("trips/t1/votes/s1_a").set({ stopId: "s1", uid: "a", type: "boost" });
  await settle();
  assert.strictEqual((await stamps("t1")).votes, true);
  assert.strictEqual((await db.doc("trips/t1/stops/s1").get()).get("boostCount"), 1);
});

test("the voter never gets their own push; a vote on a removed stop doesn't recreate it", async () => {
  await db.doc("trips/t2").set({ title: "T2", organizerId: "a", memberIds: ["a"] });
  await db.doc("trips/t2/votes/gone_a").set({ stopId: "gone", uid: "a", type: "boost" });
  await settle();
  assert.deepStrictEqual(await stamps("t2"), { plan: false, votes: false });
  assert.strictEqual((await db.doc("trips/t2/stops/gone").get()).exists, false);
});

test("joining a trip increments plansJoined once for non-organizers", async () => {
  const initialPlansJoined = (await db.doc("publicProfiles/b").get()).get("plansJoined");
  await db.doc("trips/t3").set({ title: "T3", organizerId: "a", memberIds: ["a"] });
  await settle();
  assert.strictEqual((await db.doc("publicProfiles/a").get()).get("plansJoined"), 0);

  await db.doc("trips/t3").update({ memberIds: FieldValue.arrayUnion("b") });
  await settle();
  assert.strictEqual((await db.doc("publicProfiles/b").get()).get("plansJoined"), initialPlansJoined + 1);

  await db.doc("trips/t3").update({ memberIds: FieldValue.arrayRemove("b") });
  await settle();
  await db.doc("trips/t3").update({ memberIds: FieldValue.arrayUnion("b") });
  await settle();
  assert.strictEqual((await db.doc("publicProfiles/b").get()).get("plansJoined"), initialPlansJoined + 1);
});

test("a stop edit with no known editor sends nothing (never the editor's own push)", async () => {
  await db.doc("trips/t4").set({ title: "T4", organizerId: "a", memberIds: ["a", "b"] });
  await db.doc("trips/t4/stops/s1").set({ placeId: "p1", order: 0, dayIndex: 0, startTime: "09:00" });
  await settle();
  assert.strictEqual((await stamps("t4")).plan, false);
});

test("stopActor prefers the editedBy stamp over the event's auth info", () => {
  assert.strictEqual(stopActor({ editedBy: "a" }, "app_user", "b"), "a");
  assert.strictEqual(stopActor({}, "app_user", "b"), "b");
  assert.strictEqual(stopActor(undefined, "app_user", "b"), "b");
  assert.strictEqual(stopActor({}, "service_account", "svc"), undefined);
  assert.strictEqual(stopActor(undefined, "unknown", undefined), undefined);
});
