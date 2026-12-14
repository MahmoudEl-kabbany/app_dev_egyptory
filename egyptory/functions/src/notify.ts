import { getFirestore, FieldValue } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import { logger } from "firebase-functions";
import { Col } from "./paths";

export interface Push {
  title: string;
  body: string;
  /** An AppRoutes location, e.g. /trips/abc/requests */
  route: string;
}

/**
 * Sends a push to every device of the given users and prunes dead tokens.
 * Tokens live in users/{uid}.fcmTokens (written by NotificationService).
 */
export async function notifyUsers(uids: string[], push: Push): Promise<void> {
  const unique = [...new Set(uids)].filter(Boolean);
  if (unique.length === 0) return;
  const db = getFirestore();
  const snaps = await db.getAll(...unique.map((u) => db.doc(`${Col.users}/${u}`)));
  const owners: { uid: string; token: string }[] = [];
  for (const s of snaps) {
    const tokens: string[] = (s.get("fcmTokens") as string[] | undefined) ?? [];
    tokens.forEach((t) => owners.push({ uid: s.id, token: t }));
  }
  if (owners.length === 0) return;

  const res = await getMessaging().sendEachForMulticast({
    tokens: owners.map((o) => o.token),
    notification: { title: push.title, body: push.body },
    data: { route: push.route },
    // "trip_updates" is the app's high-importance channel (MainActivity.kt),
    // so background pushes pop up on screen instead of only in the tray.
    android: { priority: "high", notification: { channelId: "trip_updates" } },
  });

  // Remove tokens FCM says are no longer valid.
  const dead = res.responses
    .map((r, i) => ({ r, o: owners[i] }))
    .filter(({ r }) =>
      r.error?.code === "messaging/registration-token-not-registered" ||
      r.error?.code === "messaging/invalid-registration-token");
  await Promise.all(dead.map(({ o }) =>
    db.doc(`${Col.users}/${o.uid}`).update({ fcmTokens: FieldValue.arrayRemove(o.token) })));
  // Which account each failure belongs to and why (uid and token shortened).
  const why = res.responses
    .map((r, i) => r.success ? null : `${owners[i].uid.slice(0, 6)}/${owners[i].token.slice(0, 6)}: ${r.error?.code} ${r.error?.message ?? ""}`)
    .filter(Boolean);
  logger.info(`push "${push.title}" to [${unique.map((u) => u.slice(0, 6)).join(", ")}] → ` +
    `${res.successCount} ok, ${res.failureCount} failed${why.length ? ` (${why.join("; ")})` : ""}`);
}
