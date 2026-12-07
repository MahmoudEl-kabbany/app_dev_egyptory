/**
 * Egyptory Cloud Functions (proposal section 5): "Cloud Functions handle the
 * server-side events: sending push notifications when a plan, vote or join
 * request changes, and hiding photos that receive several reports."
 *
 * Owners:
 *   - Mahmoud Ashraf: push notifications (onStopWritten, onVoteWritten, onJoinRequestWritten)
 *   - Mahmoud Magdy:  moderation + ratings + passport (onReportCreated, onReviewWritten, onCheckInWritten, setRole)
 *
 * Run locally:  npm run build && firebase emulators:start
 * Deploy:       firebase deploy --only functions   (needs the Blaze plan)
 */
import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { FieldValue, getFirestore, Timestamp } from "firebase-admin/firestore";
import { setGlobalOptions } from "firebase-functions";
import {
  onDocumentCreated,
  onDocumentWritten,
  onDocumentWrittenWithAuthContext,
} from "firebase-functions/firestore";
import { HttpsError, onCall } from "firebase-functions/https";
import { PLAN_PUSH_THROTTLE_SECONDS, REGION, REPORT_HIDE_THRESHOLD } from "./config";
import { notifyUsers } from "./notify";
import { Col, Routes } from "./paths";

initializeApp();
setGlobalOptions({ region: REGION, maxInstances: 5 });
const db = () => getFirestore();

// -----------------------------------------------------------------------------
// Helpers
// -----------------------------------------------------------------------------
async function getTrip(tripId: string) {
  const snap = await db().doc(`${Col.trips}/${tripId}`).get();
  return snap.exists ? snap : null;
}

/** True if we may send another "plan changed" push for this trip now. */
async function claimPlanPushSlot(tripId: string): Promise<boolean> {
  const ref = db().doc(`${Col.trips}/${tripId}`);
  return db().runTransaction(async (tx) => {
    const t = await tx.get(ref);
    const last = t.get("lastPlanPushAt") as Timestamp | undefined;
    const now = Timestamp.now();
    if (last && now.seconds - last.seconds < PLAN_PUSH_THROTTLE_SECONDS) return false;
    tx.update(ref, { lastPlanPushAt: now });
    return true;
  });
}

// =============================================================================
// TRIPS: owner Mahmoud Ashraf
// =============================================================================

/** A stop was added/edited/removed: tell the other members (throttled). */
export const onStopWritten = onDocumentWrittenWithAuthContext(
  `${Col.trips}/{tripId}/${Col.stops}/{stopId}`,
  async (event) => {
    const { tripId } = event.params;
    const trip = await getTrip(tripId);
    if (!trip) return;
    // Counter-only updates come from onVoteWritten: don't notify for them.
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (before && after && before.placeId === after.placeId && before.order === after.order &&
        before.startTime === after.startTime && before.dayIndex === after.dayIndex) return;
    if (!(await claimPlanPushSlot(tripId))) return;
    const others = (trip.get("memberIds") as string[]).filter((u) => u !== event.authId);
    await notifyUsers(others, {
      title: `${trip.get("title") ?? "Your trip"}: plan updated`,
      body: "Someone changed the plan. Tap to see it.",
      route: Routes.trip(tripId),
    });
  },
);

/** Recount boosts/vetoes for the stop and notify members (throttled). */
export const onVoteWritten = onDocumentWrittenWithAuthContext(
  `${Col.trips}/{tripId}/${Col.votes}/{voteId}`,
  async (event) => {
    const { tripId } = event.params;
    const vote = event.data?.after.data() ?? event.data?.before.data();
    if (!vote) return;
    const votes = await db().collection(`${Col.trips}/${tripId}/${Col.votes}`)
      .where("stopId", "==", vote.stopId).get();
    let boost = 0;
    let veto = 0;
    votes.forEach((v) => (v.get("type") === "veto" ? veto++ : boost++));
    await db().doc(`${Col.trips}/${tripId}/${Col.stops}/${vote.stopId}`)
      .set({ boostCount: boost, vetoCount: veto }, { merge: true });

    const trip = await getTrip(tripId);
    if (!trip || !(await claimPlanPushSlot(tripId))) return;
    const others = (trip.get("memberIds") as string[]).filter((u) => u !== event.authId);
    await notifyUsers(others, {
      title: `${trip.get("title") ?? "Your trip"}: new votes`,
      body: "Your group is voting on stops.",
      route: Routes.trip(tripId),
    });
  },
);

/** New request → organizer. Decision → requester. */
export const onJoinRequestWritten = onDocumentWritten(
  `${Col.trips}/{tripId}/${Col.joinRequests}/{requesterId}`,
  async (event) => {
    const { tripId, requesterId } = event.params;
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!after) return;
    const trip = await getTrip(tripId);
    if (!trip) return;
    const title = trip.get("title") ?? "your plan";

    if (!before && after.status === "pending") {
      await notifyUsers([trip.get("organizerId")], {
        title: "New join request",
        body: `Someone wants to join ${title}.`,
        route: Routes.tripRequests(tripId),
      });
    } else if (before?.status !== after.status && ["accepted", "rejected"].includes(after.status)) {
      const accepted = after.status === "accepted";
      await notifyUsers([requesterId], {
        title: accepted ? "You're in!" : "Join request declined",
        body: accepted ? `You joined ${title}.` : `The organizer of ${title} declined this time.`,
        route: accepted ? Routes.trip(tripId) : Routes.publicPlans,
      });
    }
  },
);

// =============================================================================
// SAFETY, REVIEWS, PASSPORT, ROLES: owner Mahmoud Magdy
// =============================================================================

/** "A reported photo hides itself after a few reports." */
export const onReportCreated = onDocumentCreated(`${Col.reports}/{reportId}`, async (event) => {
  const report = event.data?.data();
  if (!report || report.targetType !== "photo") return; // TODO(magdy): reviews / tips / users
  const ref = db().doc(`${Col.photos}/${report.targetId}`);
  await db().runTransaction(async (tx) => {
    const photo = await tx.get(ref);
    if (!photo.exists) return;
    const count = ((photo.get("reportCount") as number | undefined) ?? 0) + 1;
    tx.update(ref, { reportCount: count, hidden: count >= REPORT_HIDE_THRESHOLD });
  });
});


/** Recalculate source ratings so retries, edits and deletes converge. */
export const onReviewWritten = onDocumentWritten(`${Col.reviews}/{reviewId}`, async (event) => {
  const review = event.data?.after.data() ?? event.data?.before.data();
  if (!review || !["place", "tripMate"].includes(review.targetType)) return;
  const target = db().doc(`${review.targetType === "place" ? Col.places : Col.publicProfiles}/${review.targetId}`);
  await db().runTransaction(async (tx) => {
    const previous = await tx.get(target);
    if (!previous.exists) return;
    const rows = await tx.get(db().collection(Col.reviews).where("targetType", "==", review.targetType).where("targetId", "==", review.targetId).where("hidden", "==", false));
    const ratings = rows.docs.map(r => r.get("rating") as number);
    const count = ratings.length;
    const avg = count ? ratings.reduce((a,b) => a+b,0)/count : 0;
    tx.update(target, review.targetType === "place" ? {ratingAvg:avg,ratingCount:count} : {tripMateRating:{avg,count}});
  });
});
export { checkIn, submitTripFeedback } from "./visits";

/** Verified check-in → unlock the city on the passport. */
export const onCheckInWritten = onDocumentWritten(`${Col.checkIns}/{checkInId}`, async (event) => {
  const c = event.data?.after.data();
  if (!c?.verified) return;
  const ref = db().doc(`${Col.publicProfiles}/${c.uid}`);
  await db().runTransaction(async (tx) => {
    const p = await tx.get(ref);
    const unlocked = new Set<string>((p.get("unlockedCityIds") as string[] | undefined) ?? []);
    if (unlocked.has(c.cityId)) return;
    unlocked.add(c.cityId);
    tx.set(ref, { unlockedCityIds: FieldValue.arrayUnion(c.cityId), citiesExplored: unlocked.size }, { merge: true });
  });
});

/**
 * Copies users/{uid}.role into an Auth custom claim (`role`), so rules or
 * the client can read `request.auth.token.role`. Call after onboarding:
 *   FirebaseFunctions.instance.httpsCallable('setRole').call()
 */
export const setRole = onCall(async (req) => {
  if (!req.auth) throw new HttpsError("unauthenticated", "Sign in first");
  const user = await db().doc(`${Col.users}/${req.auth.uid}`).get();
  const role = user.get("role");
  if (!["traveler", "restaurantOwner"].includes(role)) throw new HttpsError("failed-precondition", "No profile");
  await getAuth().setCustomUserClaims(req.auth.uid, { role });
  return { role };
});
