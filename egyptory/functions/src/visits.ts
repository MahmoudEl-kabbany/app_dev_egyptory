import { createHash } from "node:crypto";
import { FieldValue, GeoPoint, getFirestore } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/https";
import { Col } from "./paths";

function identifier(value: unknown): string {
  if (typeof value !== "string" || !value || value.includes("/") || value.length > 200) {
    throw new HttpsError("invalid-argument", "Invalid identifier");
  }
  return value;
}

export const checkIn = onCall(async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in first");
  const uid = request.auth.uid;
  const placeId = identifier(request.data.placeId);
  const attemptId = identifier(request.data.attemptId);
  const { latitude, longitude, simulated = false } = request.data;
  if (!Number.isFinite(latitude) || !Number.isFinite(longitude) ||
      Math.abs(latitude) > 90 || Math.abs(longitude) > 180 || typeof simulated !== "boolean") {
    throw new HttpsError("invalid-argument", "Invalid position");
  }
  if (simulated && process.env.FUNCTIONS_EMULATOR !== "true") {
    throw new HttpsError("failed-precondition", "Simulation is available in the emulator");
  }
    const radius = request.data.radiusMeters ?? 250;
    if (typeof radius !== "number" || !Number.isFinite(radius) || radius <= 0 || radius > 250) {
      throw new HttpsError("invalid-argument", "Radius must be within 250 metres");
    }
  const db = getFirestore();
  const tripId = request.data.tripId == null ? null : identifier(request.data.tripId);
  return db.runTransaction(async (tx) => {
    const place = await tx.get(db.doc(`${Col.places}/${placeId}`));
    if (!place.exists) throw new HttpsError("not-found", "Place unavailable");
    if (tripId) {
      const trip = await tx.get(db.doc(`${Col.trips}/${tripId}`));
      if (!trip.get("memberIds")?.includes(uid)) throw new HttpsError("permission-denied", "Join the trip first");
    }
    const history = db.collection(`${Col.users}/${uid}/${Col.visits}`);
    const visitRef = history.doc(attemptId);
    const prior = await tx.get(visitRef);
    if (prior.exists) {
      if (prior.get("placeId") !== placeId) throw new HttpsError("already-exists", "Attempt already used");
      return { verified: true, cityId: prior.get("cityId") };
    }
    const destination = place.get("location") as GeoPoint;
    const rad = Math.PI / 180;
    const a = Math.sin((latitude - destination.latitude) * rad / 2) ** 2 +
      Math.cos(latitude * rad) * Math.cos(destination.latitude * rad) *
      Math.sin((longitude - destination.longitude) * rad / 2) ** 2;
    const distance = 6371000 * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(Math.max(0, 1 - a)));
    const cityId = place.get("cityId");
    if (distance > radius) return { verified: false, cityId };
    const marker = db.doc(`${Col.checkIns}/${uid}_${placeId}`);
    const previous = await tx.get(marker);
    const visit = { uid, placeId, cityId, tripId, location: new GeoPoint(latitude, longitude),
      simulated, verified: true, createdAt: FieldValue.serverTimestamp() };
    if (previous.exists && previous.get("verified") && !previous.get("historyStarted")) {
      tx.set(history.doc(`legacy_${placeId}`), previous.data()!);
    }
    tx.create(visitRef, visit);
    tx.set(marker, { ...visit, createdAt: previous.get("createdAt") ?? visit.createdAt, historyStarted: true });
    return { verified: true, cityId };
  });
});

export const submitTripFeedback = onCall(async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in first");
  const uid = request.auth.uid;
  const tripId = identifier(request.data.tripId);
  const targetId = identifier(request.data.targetId);
  const { targetType, rating, text = "" } = request.data;
  if (!["city", "place", "tripMate"].includes(targetType) || !Number.isInteger(rating) ||
      rating < 1 || rating > 5 || typeof text !== "string" || text.length > 4000) {
    throw new HttpsError("invalid-argument", "Choose a rating from one to five");
  }
  const db = getFirestore();
  const id = "feedback_" + createHash("sha256").update(JSON.stringify([tripId, uid, targetType, targetId])).digest("hex");
  return db.runTransaction(async (tx) => {
    const trip = await tx.get(db.doc(`${Col.trips}/${tripId}`));
    if (trip.get("status") !== "completed" || !trip.get("memberIds")?.includes(uid)) {
      throw new HttpsError("permission-denied", "Complete your trip first");
    }
    if (targetType === "city" && targetId !== trip.get("cityId")) {
      throw new HttpsError("invalid-argument", "Wrong city");
    }
    if (targetType === "tripMate" && (targetId === uid || !trip.get("memberIds").includes(targetId))) {
      throw new HttpsError("invalid-argument", "Choose another trip member");
    }
    if (targetType === "place") {
      const stopId = identifier(request.data.stopId);
      const stop = await tx.get(db.doc(`${Col.trips}/${tripId}/${Col.stops}/${stopId}`));
      if (stop.get("placeId") !== targetId) throw new HttpsError("invalid-argument", "Choose a trip stop");
    }
    const existing = await tx.get(db.collection(Col.reviews).where("tripId", "==", tripId)
      .where("authorId", "==", uid).where("targetType", "==", targetType).where("targetId", "==", targetId));
    if (!existing.empty) return { id: existing.docs[0].id };
    const author = await tx.get(db.doc(`${Col.publicProfiles}/${uid}`));
    if (!author.exists) throw new HttpsError("failed-precondition", "Create your profile first");
    tx.create(db.collection(Col.reviews).doc(id), { tripId, targetType, targetId, rating, text,
      cityId: trip.get("cityId"), authorId: uid, authorName: author.get("displayName"),
      authorNationality: author.get("nationality") ?? null,
      authorLanguage: author.get("languages")?.[0] ?? "en", hidden: false,
      createdAt: FieldValue.serverTimestamp() });
    return { id };
  });
});
