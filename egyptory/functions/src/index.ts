/**
 * Egyptory Cloud Functions (proposal section 5): "Cloud Functions handle the
 * server-side events: sending push notifications when a plan, vote or join
 * request changes, and hiding photos that receive several reports."
 *
 * Owners:
 *   - Mahmoud Ashraf: push notifications (onStopWritten, onVoteWritten, onJoinRequestWritten), album sync (onTripMembersChanged), token ownership (onUserTokensChanged)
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

/**
 * True if we may send another push of this [kind] for the trip now (at most
 * one per trip per kind per PLAN_PUSH_THROTTLE_SECONDS). Plan edits and votes
 * have separate windows, so a vote right after an edit still notifies.
 * Only claim a slot when there is someone to notify.
 */
async function claimPushSlot(tripId: string, kind: "plan" | "votes"): Promise<boolean> {
  const field = kind === "plan" ? "lastPlanPushAt" : "lastVotePushAt";
  const ref = db().doc(`${Col.trips}/${tripId}`);
  return db().runTransaction(async (tx) => {
    const t = await tx.get(ref);
    const last = t.get(field) as Timestamp | undefined;
    const now = Timestamp.now();
    if (last && now.seconds - last.seconds < PLAN_PUSH_THROTTLE_SECONDS) return false;
    tx.update(ref, { [field]: now });
    return true;
  });
}

/** Everyone in the trip except whoever made the change. */
export function otherMembers(memberIds: string[] | undefined, actorId: string | undefined): string[] {
  return (memberIds ?? []).filter((u) => u && u !== actorId);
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
    const others = otherMembers(trip.get("memberIds"), event.authId);
    // Nobody else to tell (e.g. the organizer's own plan while creating the
    // trip): don't use up the throttle window.
    if (others.length === 0 || !(await claimPushSlot(tripId, "plan"))) return;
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
    // update, not set: a vote on a stop that was removed must not recreate
    // it as an empty stop (which would also look like a plan change).
    try {
      await db().doc(`${Col.trips}/${tripId}/${Col.stops}/${vote.stopId}`)
        .update({ boostCount: boost, vetoCount: veto });
    } catch (e) {
      if ((e as { code?: number }).code !== 5) throw e; // 5 = NOT_FOUND
    }

    const trip = await getTrip(tripId);
    if (!trip) return;
    // The rules make a vote's uid its writer, so that is who voted; the event's
    // auth info can be missing or a service identity (emulator, admin writes).
    const others = otherMembers(trip.get("memberIds"), (vote.uid as string | undefined) ?? event.authId);
    if (others.length === 0 || !(await claimPushSlot(tripId, "votes"))) return;
    await notifyUsers(others, {
      title: `${trip.get("title") ?? "Your trip"}: new votes`,
      body: "Your group is voting on stops.",
      route: Routes.trip(tripId),
    });
  },
);

/**
 * Keep each trip photo's `tripMemberIds` equal to the trip's members, so
 * people who join later see the group's earlier photos and people who leave
 * stop seeing them. (Clients can't do this: only a photo's owner may edit it.)
 */
export const onTripMembersChanged = onDocumentWritten(
  `${Col.trips}/{tripId}`,
  async (event) => {
    const before = (event.data?.before.get("memberIds") as string[] | undefined) ?? [];
    const after = event.data?.after.exists ? ((event.data.after.get("memberIds") as string[] | undefined) ?? []) : null;
    if (after === null) return; // trip deleted
    if (before.length === after.length && before.every((u) => after.includes(u))) return;
    const photos = await db().collection(Col.photos).where("tripId", "==", event.params.tripId).get();
    for (let i = 0; i < photos.docs.length; i += 400) {
      const batch = db().batch();
      photos.docs.slice(i, i + 400).forEach((d) => batch.update(d.ref, { tripMemberIds: after }));
      await batch.commit();
    }
  },
);

/**
 * Keep the public "plans joined" count as a count of distinct trips joined.
 * The marker makes retries idempotent and survives a member leaving/rejoining.
 */
export const onTripMembershipCounted = onDocumentWritten(
  `${Col.trips}/{tripId}`,
  async (event) => {
    const beforeData = event.data?.before.data();
    const afterData = event.data?.after.data();
    const before = (beforeData?.memberIds as string[] | undefined) ?? [];
    const after = (afterData?.memberIds as string[] | undefined) ?? [];
    const organizerId = (afterData?.organizerId as string | undefined)
      ?? (beforeData?.organizerId as string | undefined);
    const added = after.filter((uid) => !before.includes(uid) && uid !== organizerId);
    for (const uid of added) {
      const profile = db().doc(`${Col.publicProfiles}/${uid}`);
      const marker = profile.collection("joinedTrips").doc(event.params.tripId);
      await db().runTransaction(async (tx) => {
        const [counted, publicProfile] = await Promise.all([tx.get(marker), tx.get(profile)]);
        if (counted.exists) return;
        if (!publicProfile.exists) {
          throw new Error(`Cannot count trip ${event.params.tripId}: public profile ${uid} is missing`);
        }
        tx.create(marker, { tripId: event.params.tripId });
        tx.update(profile, {
          plansJoined: ((publicProfile.get("plansJoined") as number | undefined) ?? 0) + 1,
        });
      });
    }
  },
);

/**
 * A device token belongs to one account at a time: when a token is added to
 * users/{uid}, remove it from every other user. Covers switching accounts on
 * one phone even if the app couldn't drop the token at sign-out.
 */
export const onUserTokensChanged = onDocumentWritten(
  `${Col.users}/{uid}`,
  async (event) => {
    const before = (event.data?.before.get("fcmTokens") as string[] | undefined) ?? [];
    const after = (event.data?.after.get("fcmTokens") as string[] | undefined) ?? [];
    const added = after.filter((t) => !before.includes(t));
    for (const token of added) {
      const others = await db().collection(Col.users).where("fcmTokens", "array-contains", token).get();
      await Promise.all(others.docs
        .filter((d) => d.id !== event.params.uid)
        .map((d) => d.ref.update({ fcmTokens: FieldValue.arrayRemove(token) })));
    }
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

/** Hide reported content at the threshold; the private marker makes retries idempotent. */
export const onReportCreated = onDocumentCreated(`${Col.reports}/{reportId}`, async (event) => {
  const report = event.data?.data();
  if (!report || !["photo", "review", "tip"].includes(report.targetType)) return;
  const collection = report.targetType === "photo"
    ? Col.photos
    : report.targetType === "review"
      ? Col.reviews
      : Col.tips;
  const targetRef = db().doc(`${collection}/${report.targetId}`);
  const eventRef = db().doc(`${Col.moderationEvents}/${report.targetType}_${event.params.reportId}`);
  await db().runTransaction(async (tx) => {
    const processed = await tx.get(eventRef);
    if (processed.exists) return;
    const target = await tx.get(targetRef);
    if (!target.exists) return;
    const previousCount = target.get("reportCount");
    const count = (typeof previousCount === "number" ? previousCount : 0) + 1;
    tx.set(eventRef, {
      targetType: report.targetType,
      targetId: report.targetId,
      processedAt: FieldValue.serverTimestamp(),
    });
    tx.update(targetRef, { reportCount: count, hidden: count >= REPORT_HIDE_THRESHOLD });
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
