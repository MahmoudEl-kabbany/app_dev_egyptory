const { before, after, test } = require("node:test");
const assert = require("node:assert/strict");
const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const { ref, uploadBytes, getBytes, deleteObject, getMetadata } = require("firebase/storage");

let env;
before(async () => {
  const [host, port] = process.env.FIREBASE_STORAGE_EMULATOR_HOST.split(":");
  env = await initializeTestEnvironment({
    projectId: "demo-egyptory-rules",
    storage: { host, port: Number(port) },
  });
});
after(async () => { if (env) await env.cleanup(); });

test("profile photo can be replaced and removed only by its owner", async () => {
  const owner = env.authenticatedContext("alice").storage();
  const viewer = env.authenticatedContext("bob").storage();
  const original = ref(owner, "users/alice/profile.jpg");
  const replacement = ref(owner, "users/alice/profile-0123456789abcdef0123456789abcdef.jpg");
  const image = { contentType: "image/jpeg" };
  await assertSucceeds(uploadBytes(original, Uint8Array.of(1), image));
  await assertSucceeds(uploadBytes(replacement, Uint8Array.of(2), image));
  await assertFails(uploadBytes(ref(viewer, replacement.fullPath), Uint8Array.of(3), image));
  await assertFails(deleteObject(ref(viewer, original.fullPath)));
  await assertFails(deleteObject(ref(viewer, replacement.fullPath)));
  await assertSucceeds(deleteObject(original));
  await assert.rejects(getMetadata(original), { code: "storage/object-not-found" });
  assert.deepEqual(new Uint8Array(await getBytes(ref(viewer, replacement.fullPath))), Uint8Array.of(2));
  await assertSucceeds(deleteObject(replacement));
  await assert.rejects(getMetadata(replacement), { code: "storage/object-not-found" });
});

test("profile photo rules keep image restrictions and limit deletion to photo paths", async () => {
  const owner = env.authenticatedContext("alice").storage();
  await assertFails(uploadBytes(ref(owner, "users/alice/profile.jpg"), Uint8Array.of(1), { contentType: "text/plain" }));
  const other = ref(owner, "users/alice/other.jpg");
  await assertSucceeds(uploadBytes(other, Uint8Array.of(1), { contentType: "image/jpeg" }));
  await assertFails(deleteObject(other));
});
