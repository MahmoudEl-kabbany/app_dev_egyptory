/** Kept free of side effects so tests can import it. */

/** The user who wrote a stop: its `editedBy` stamp, else a real app user's auth id. */
export function stopActor(
  after: { editedBy?: unknown } | undefined,
  authType: string | undefined,
  authId: string | undefined,
): string | undefined {
  if (typeof after?.editedBy === "string" && after.editedBy) return after.editedBy;
  return authType === "app_user" && authId ? authId : undefined;
}
