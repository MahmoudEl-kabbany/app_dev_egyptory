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
import { logger, setGlobalOptions } from "firebase-functions";
import { onSchedule } from "firebase-functions/v2/scheduler";
import {
  onDocumentCreated,
  onDocumentWritten,
  onDocumentWrittenWithAuthContext,
} from "firebase-functions/firestore";
import { HttpsError, onCall } from "firebase-functions/https";
import { PLAN_PUSH_THROTTLE_SECONDS, REGION, REPORT_HIDE_THRESHOLD } from "./config";
import { stopActor } from "./actor";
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

export const expireRestaurantPageTapMarkers = onSchedule("every day 00:20", async () => {
  const expired = await db().collection(Col.restaurantPageTapMarkers)
    .where("expiresAt", "<=", Timestamp.now())
    .get();
  for (let i = 0; i < expired.docs.length; i += 400) {
    const batch = db().batch();
    expired.docs.slice(i, i + 400).forEach((marker) => batch.delete(marker.ref));
    await batch.commit();
  }
});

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
    await syncRestaurantPlanMarkers(tripId, before?.placeId, after?.placeId);
    // Who made the change: the app stamps `editedBy` on every stop it writes.
    // The event's auth info is a fallback only (on the real project it didn't
    // identify the editor, so they were notified about their own change).
    const actor = stopActor(after, event.authType, event.authId);
    if (!actor) {
      // e.g. a lone delete with no auth info: better silent than self-notify.
      logger.warn(`onStopWritten: editor unknown (authType=${event.authType}), no push`);
      return;
    }
    const others = otherMembers(trip.get("memberIds"), actor);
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
  if (!review || !["place", "restaurant", "tripMate"].includes(review.targetType)) return;
  const collection = review.targetType === "place"
    ? Col.places
    : review.targetType === "restaurant"
      ? Col.restaurants
      : Col.publicProfiles;
  const target = db().doc(`${collection}/${review.targetId}`);
  await db().runTransaction(async (tx) => {
    const previous = await tx.get(target);
    if (!previous.exists) return;
    const visibleReviews = (type: string, id: string) => db().collection(Col.reviews)
      .where("targetType", "==", type).where("targetId", "==", id).where("hidden", "==", false);
    const linkedId = previous.get(review.targetType === "restaurant" ? "placeId" : "restaurantId");
    const linkedPath = review.targetType === "restaurant" ? Col.places : Col.restaurants;
    const linked = review.targetType !== "tripMate" && typeof linkedId === "string" && linkedId
      ? await tx.get(db().doc(`${linkedPath}/${linkedId}`))
      : null;
    const restaurant = review.targetType === "restaurant"
      ? previous
      : linked?.get("placeId") === target.id ? linked : null;
    const place = review.targetType === "place" ? previous : linked;
    const rows = await tx.get(visibleReviews(review.targetType, target.id));
    const ratings = rows.docs.map(row => Number(row.get("rating")));
    if (restaurant && place?.exists) {
      const otherType = review.targetType === "restaurant" ? "place" : "restaurant";
      const otherId = otherType === "place" ? place.id : restaurant.id;
      const otherRows = await tx.get(visibleReviews(otherType, otherId));
      ratings.push(...otherRows.docs.map(row => Number(row.get("rating"))));
    }
    const validRatings = ratings.filter(Number.isFinite);
    const count = validRatings.length;
    const avg = count ? validRatings.reduce((a, b) => a + b, 0) / count : 0;
    if (review.targetType === "tripMate") {
      tx.update(target, { tripMateRating: { avg, count } });
    } else {
      if (restaurant) tx.update(restaurant.ref, { ratingAvg: avg });
      if (place?.exists) tx.update(place.ref, { ratingAvg: avg, ratingCount: count });
    }
  });
});

// =============================================================================
// RESTAURANTS: owner listings, trusted featuring, and planner statistics
// =============================================================================

function isoWeek(date: Date): string {
  const day = new Date(Date.UTC(date.getUTCFullYear(), date.getUTCMonth(), date.getUTCDate()));
  day.setUTCDate(day.getUTCDate() + 4 - (day.getUTCDay() || 7));
  const yearStart = new Date(Date.UTC(day.getUTCFullYear(), 0, 1));
  const week = Math.ceil((((day.getTime() - yearStart.getTime()) / 86400000) + 1) / 7);
  return `${day.getUTCFullYear()}-${String(week).padStart(2, "0")}`;
}

function utcDay(date: Date): string {
  return date.toISOString().slice(0, 10);
}

async function syncRestaurantPlanMarkers(tripId: string, beforePlaceId?: string, afterPlaceId?: string): Promise<void> {
  const placeIds = new Set([beforePlaceId, afterPlaceId].filter((id): id is string => !!id));
  if (placeIds.size === 0) return;
  const week = isoWeek(new Date());
  const tripRef = db().doc(`${Col.trips}/${tripId}`);
  const trip = await tripRef.get();
  if (!trip.exists || trip.get("status") === "completed") return;
  for (const placeId of placeIds) {
    const restaurants = await db().collection(Col.restaurants).where("placeId", "==", placeId).get();
    for (const restaurant of restaurants.docs) {
      const allStops = await db().collection(`${Col.trips}/${tripId}/${Col.stops}`).where("placeId", "==", placeId).get();
      const matches = !allStops.empty;
      const marker = db().doc(`${Col.restaurantPlanMarkers}/${restaurant.id}_${week}_${tripId}`);
      await db().runTransaction(async (tx) => {
        const [markerSnap, restaurantSnap] = await Promise.all([tx.get(marker), tx.get(restaurant.ref)]);
        if (!restaurantSnap.exists) return;
        const currentWeek = restaurantSnap.get("plansThisWeekWeek") as string | undefined;
        const count = currentWeek === week ? Number(restaurantSnap.get("plansThisWeek") ?? 0) : 0;
        if (matches && !markerSnap.exists) {
          tx.create(marker, { restaurantId: restaurant.id, tripId, week, createdAt: FieldValue.serverTimestamp() });
          tx.update(restaurant.ref, { plansThisWeek: count + 1, plansThisWeekWeek: week });
        } else if (matches && markerSnap.exists && currentWeek !== week) {
          tx.update(restaurant.ref, { plansThisWeek: 1, plansThisWeekWeek: week });
        } else if (!matches && markerSnap.exists) {
          tx.delete(marker);
          tx.update(restaurant.ref, { plansThisWeek: Math.max(0, count - 1), plansThisWeekWeek: week });
        } else if (currentWeek !== week) {
          tx.update(restaurant.ref, { plansThisWeek: count, plansThisWeekWeek: week });
        }
      });
    }
  }
}

export const onRestaurantWritten = onDocumentWritten(`${Col.restaurants}/{restaurantId}`, async (event) => {
  const after = event.data?.after;
  if (!after?.exists) return;
  await db().runTransaction(async (tx) => {
    const restaurant = (await tx.get(after.ref)).data();
    if (!restaurant?.placeId || !restaurant.location || !restaurant.cityId || !restaurant.nameEn || !restaurant.nameAr) return;
    const place = db().doc(`${Col.places}/${restaurant.placeId}`);
    tx.set(place, {
      cityId: restaurant.cityId,
      nameEn: restaurant.nameEn,
      nameAr: restaurant.nameAr,
      type: "restaurant",
      tags: restaurant.tags ?? [],
      location: restaurant.location,
      openingHours: restaurant.openingHours ?? {},
      avgVisitMin: restaurant.avgVisitMin ?? 75,
      outdoor: restaurant.outdoor === true,
      restaurantId: event.params.restaurantId,
      featured: restaurant.featuredUntil instanceof Timestamp && restaurant.featuredUntil.toMillis() > Date.now(),
      descriptionEn: restaurant.descriptionEn ?? null,
      descriptionAr: restaurant.descriptionAr ?? null,
    }, { merge: true });
  });
});

export const requestFeaturing = onCall(async (req) => {
  if (!req.auth) throw new HttpsError("unauthenticated", "Sign in first");
  const restaurantId = req.data?.restaurantId;
  const requestId = req.data?.requestId;
  const periodDays = req.data?.periodDays;
  const slots = req.data?.slots;
  const familyTrips = req.data?.familyTrips;
  if (typeof restaurantId !== "string" || !restaurantId || typeof requestId !== "string" || !requestId ||
      ![7, 30, 90].includes(periodDays) || !Array.isArray(slots) ||
      slots.length === 0 || slots.some((slot: unknown) => !["lunch", "dinner"].includes(String(slot))) ||
      typeof familyTrips !== "boolean") {
    throw new HttpsError("invalid-argument", "The featuring request is invalid");
  }
  const uid = req.auth.uid;
  const user = await db().doc(`${Col.users}/${uid}`).get();
  if (!user.exists || user.get("role") !== "restaurantOwner") {
    throw new HttpsError("permission-denied", "Restaurant owner access is required");
  }
  const restaurantRef = db().doc(`${Col.restaurants}/${restaurantId}`);
  const requestRef = restaurantRef.collection("featuringRequests").doc(requestId);
  const now = Timestamp.now();
  return db().runTransaction(async (tx) => {
    const [restaurant, existingRequest] = await Promise.all([tx.get(restaurantRef), tx.get(requestRef)]);
    if (!restaurant.exists || restaurant.get("ownerId") !== uid) {
      throw new HttpsError("permission-denied", "You do not own this restaurant");
    }
    if (existingRequest.exists) {
      const existing = existingRequest.data()!;
      const samePayload = existing.ownerId === uid && existing.periodDays === periodDays &&
        JSON.stringify([...(existing.slots as string[] ?? [])].sort()) === JSON.stringify([...slots].sort()) &&
        existing.familyTrips === familyTrips;
      if (!samePayload) throw new HttpsError("already-exists", "This request ID was already used");
      return { requestId, status: existing.status };
    }
    if (familyTrips && restaurant.get("familyFriendly") !== true) {
      throw new HttpsError("failed-precondition", "This restaurant is not marked family-friendly");
    }
    const pendingId = restaurant.get("pendingFeaturingRequestId") as string | undefined;
    const activeId = restaurant.get("activeFeaturingRequestId") as string | undefined;
    const activeUntil = restaurant.get("featuredUntil") as Timestamp | undefined;
    if (pendingId) throw new HttpsError("failed-precondition", "A featuring request is already pending");
    if (activeUntil && activeUntil.toMillis() > now.toMillis()) {
      throw new HttpsError("failed-precondition", "This restaurant already has an active campaign");
    }
    if (activeId || activeUntil) {
      const oldRequest = activeId
        ? restaurantRef.collection("featuringRequests").doc(activeId)
        : null;
      const oldRequestSnap = oldRequest ? await tx.get(oldRequest) : null;
      const placeId = restaurant.get("placeId") as string | undefined;
      const placeRef = placeId ? db().doc(`${Col.places}/${placeId}`) : null;
      const placeSnap = placeRef ? await tx.get(placeRef) : null;
      if (oldRequest && oldRequestSnap?.exists) {
        tx.update(oldRequest, { status: "expired", expiredAt: now });
      }
      if (placeRef && placeSnap?.exists) tx.update(placeRef, { featured: false });
    }
    tx.create(requestRef, {
      ownerId: uid,
      periodDays,
      slots: [...new Set(slots as string[])],
      familyTrips,
      status: "pending",
      createdAt: now,
    });
    tx.update(restaurantRef, {
      pendingFeaturingRequestId: requestId,
      ...(activeId || activeUntil ? {
        activeFeaturingRequestId: FieldValue.delete(),
        featuredUntil: FieldValue.delete(),
        featuredSlots: FieldValue.delete(),
        featuredForFamilyTrips: FieldValue.delete(),
      } : {}),
    });
    return { requestId, status: "pending" };
  });
});

export const onFeaturingRequestCreated = onDocumentCreated(
  `${Col.restaurants}/{restaurantId}/featuringRequests/{requestId}`,
  async (event) => {
    const request = event.data?.data();
    if (!request || request.status !== "pending") return;
    const restaurantRef = db().doc(`${Col.restaurants}/${event.params.restaurantId}`);
    const requestRef = event.data!.ref;
    await db().runTransaction(async (tx) => {
      const [currentRequest, restaurant] = await Promise.all([tx.get(requestRef), tx.get(restaurantRef)]);
      if (!currentRequest.exists || !restaurant.exists || currentRequest.get("status") !== "pending") return;
      if (restaurant.get("ownerId") !== currentRequest.get("ownerId") ||
          restaurant.get("pendingFeaturingRequestId") !== event.params.requestId) {
        tx.update(requestRef, { status: "rejected", rejectedAt: FieldValue.serverTimestamp() });
        return;
      }
      const slots = currentRequest.get("slots") as string[];
      const familyTrips = currentRequest.get("familyTrips") === true;
      if (![7, 30, 90].includes(currentRequest.get("periodDays")) || !Array.isArray(slots) ||
          slots.length === 0 || slots.some((slot) => !["lunch", "dinner"].includes(slot)) ||
          (familyTrips && restaurant.get("familyFriendly") !== true)) {
        tx.update(requestRef, { status: "rejected", rejectedAt: FieldValue.serverTimestamp() });
        tx.update(restaurantRef, { pendingFeaturingRequestId: FieldValue.delete() });
        return;
      }
      const placeId = restaurant.get("placeId") as string | undefined;
      const placeRef = placeId ? db().doc(`${Col.places}/${placeId}`) : null;
      const place = placeRef ? await tx.get(placeRef) : null;
      const approvedAt = Timestamp.now();
      const expiresAt = Timestamp.fromMillis(approvedAt.toMillis() + Number(currentRequest.get("periodDays")) * 86400000);
      tx.update(requestRef, { status: "approved", approvedAt, expiresAt });
      tx.update(restaurantRef, {
        pendingFeaturingRequestId: FieldValue.delete(),
        activeFeaturingRequestId: event.params.requestId,
        featuredUntil: expiresAt,
        featuredSlots: slots,
        featuredForFamilyTrips: familyTrips,
      });
      if (placeRef && place?.exists) tx.update(placeRef, { featured: true });
    });
  },
);

export const expireFeaturingCampaigns = onSchedule("every 15 minutes", async () => {
  const now = Timestamp.now();
  const ended = await db().collection(Col.restaurants)
    .where("featuredUntil", "<=", now)
    .get();
  for (const restaurantDoc of ended.docs) {
    await db().runTransaction(async (tx) => {
      const current = await tx.get(restaurantDoc.ref);
      const requestId = current.get("activeFeaturingRequestId") as string | undefined;
      const until = current.get("featuredUntil") as Timestamp | undefined;
      if (!requestId || !until || until.toMillis() > now.toMillis()) return;
      const requestRef = restaurantDoc.ref.collection("featuringRequests").doc(requestId);
      const placeId = current.get("placeId") as string | undefined;
      const placeRef = placeId ? db().doc(`${Col.places}/${placeId}`) : null;
      const [request, place] = await Promise.all([
        tx.get(requestRef),
        placeRef ? tx.get(placeRef) : Promise.resolve(null),
      ]);
      if (request.exists && request.get("status") === "approved") {
        tx.update(requestRef, { status: "expired", expiredAt: now });
      }
      tx.update(restaurantDoc.ref, {
        activeFeaturingRequestId: FieldValue.delete(),
        featuredUntil: FieldValue.delete(),
        featuredSlots: FieldValue.delete(),
        featuredForFamilyTrips: FieldValue.delete(),
      });
      if (placeRef && place?.exists) tx.update(placeRef, { featured: false });
    });
  }
});

export const recordRestaurantPageTap = onCall(async (req) => {
  if (!req.auth) throw new HttpsError("unauthenticated", "Sign in first");
  const restaurantId = req.data?.restaurantId;
  if (typeof restaurantId !== "string" || !restaurantId) {
    throw new HttpsError("invalid-argument", "A restaurant ID is required");
  }
  const uid = req.auth.uid;
  const day = utcDay(new Date());
  const restaurantRef = db().doc(`${Col.restaurants}/${restaurantId}`);
  const marker = db().doc(`${Col.restaurantPageTapMarkers}/${restaurantId}_${uid}_${day}`);
  return db().runTransaction(async (tx) => {
    const [restaurant, counted] = await Promise.all([tx.get(restaurantRef), tx.get(marker)]);
    if (!restaurant.exists) throw new HttpsError("not-found", "Restaurant not found");
    if (restaurant.get("ownerId") === uid || counted.exists) return { recorded: false };
    const tomorrow = new Date(`${day}T00:00:00.000Z`);
    tomorrow.setUTCDate(tomorrow.getUTCDate() + 1);
    tx.create(marker, {
      restaurantId,
      viewerId: uid,
      day,
      expiresAt: Timestamp.fromDate(tomorrow),
      createdAt: FieldValue.serverTimestamp(),
    });
    tx.update(restaurantRef, { pageTaps: Number(restaurant.get("pageTaps") ?? 0) + 1 });
    return { recorded: true };
  });
});

export const resetRestaurantPlanCounts = onSchedule("5 0 * * 1", async () => {
  const week = isoWeek(new Date());
  const restaurants = await db().collection(Col.restaurants).get();
  for (const restaurant of restaurants.docs) {
    await db().runTransaction(async (tx) => {
      const current = await tx.get(restaurant.ref);
      if (current.get("plansThisWeekWeek") === week) return;
      tx.update(restaurant.ref, { plansThisWeek: 0, plansThisWeekWeek: week });
    });
  }
  const staleMarkers = await db().collection(Col.restaurantPlanMarkers).where("week", "!=", week).get();
  for (let i = 0; i < staleMarkers.docs.length; i += 400) {
    const batch = db().batch();
    staleMarkers.docs.slice(i, i + 400).forEach((marker) => batch.delete(marker.ref));
    await batch.commit();
  }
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
