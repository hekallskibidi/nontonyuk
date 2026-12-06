import { after, before, beforeEach, test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from "@firebase/rules-unit-testing";
import {
  deleteDoc,
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
} from "firebase/firestore";

let testEnv;

before(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: "demo-nontonyuk",
    firestore: {
      rules: readFileSync(
        new URL("../firestore.rules", import.meta.url),
        "utf8"
      ),
    },
  });
});

after(async () => {
  if (testEnv) await testEnv.cleanup();
});

beforeEach(async () => {
  await testEnv.clearFirestore();
});

function watchRef(db, uid, id) {
  return doc(db, `users/${uid}/watchlist/${id}`);
}

function validPayload(id, overrides = {}) {
  return {
    showId: id,
    name: "Sample Series",
    imageUrl: null,
    genres: ["Drama"],
    summary: null,
    premiered: null,
    rating: 8.4,
    status: "to_watch",
    note: "",
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    ...overrides,
  };
}

async function seedDoc(uid = "alice", id = "101") {
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const timestamp = Timestamp.fromMillis(1700000000000);

    await setDoc(
      watchRef(context.firestore(), uid, id),
      {
        showId: id,
        name: "Sample Series",
        imageUrl: null,
        genres: ["Drama"],
        summary: null,
        premiered: null,
        rating: 8.4,
        status: "to_watch",
        note: "",
        createdAt: timestamp,
        updatedAt: timestamp,
      }
    );
  });
}

test("owner can create and read own watchlist", async () => {
  const db = testEnv.authenticatedContext("alice").firestore();
  const ref = watchRef(db, "alice", "101");

  await assertSucceeds(setDoc(ref, validPayload("101")));

  const snapshot = await assertSucceeds(getDoc(ref));
  assert.equal(snapshot.exists(), true);
  assert.equal(snapshot.data().showId, "101");
});

test("guest cannot read or create watchlist", async () => {
  await seedDoc("alice", "101");

  const db = testEnv.unauthenticatedContext().firestore();

  await assertFails(
    getDoc(watchRef(db, "alice", "101"))
  );

  await assertFails(
    setDoc(
      watchRef(db, "guest", "202"),
      validPayload("202")
    )
  );
});

test("account B cannot read, update, or delete account A data", async () => {
  await seedDoc("alice", "101");

  const bob = testEnv.authenticatedContext("bob").firestore();
  const ref = watchRef(bob, "alice", "101");

  await assertFails(getDoc(ref));

  await assertFails(
    updateDoc(ref, {
      note: "Unauthorized",
      updatedAt: serverTimestamp(),
    })
  );

  await assertFails(deleteDoc(ref));
});

test("owner can update and delete own document", async () => {
  await seedDoc("alice", "101");

  const db = testEnv.authenticatedContext("alice").firestore();
  const ref = watchRef(db, "alice", "101");

  const before = await getDoc(ref);
  const originalCreatedAt = before.data().createdAt.toMillis();

  await assertSucceeds(
    updateDoc(ref, {
      status: "watching",
      note: "Testing notes",
      updatedAt: serverTimestamp(),
    })
  );

  const afterUpdate = await getDoc(ref);
  assert.equal(afterUpdate.data().status, "watching");
  assert.equal(afterUpdate.data().note, "Testing notes");
  assert.equal(
    afterUpdate.data().createdAt.toMillis(),
    originalCreatedAt
  );

  await assertSucceeds(deleteDoc(ref));

  const afterDelete = await getDoc(ref);
  assert.equal(afterDelete.exists(), false);
});

test("create rejects missing and unexpected fields", async () => {
  const db = testEnv.authenticatedContext("alice").firestore();

  const missing = validPayload("102");
  delete missing.name;

  await assertFails(
    setDoc(watchRef(db, "alice", "102"), missing)
  );

  const extra = validPayload("103", {
    unexpectedField: true,
  });

  await assertFails(
    setDoc(watchRef(db, "alice", "103"), extra)
  );
});

test("create rejects invalid status, note, and rating", async () => {
  const db = testEnv.authenticatedContext("alice").firestore();

  const invalidCases = [
    ["201", { status: "invalid_status" }],
    ["202", { note: "x".repeat(2001) }],
    ["203", { rating: -1 }],
    ["204", { rating: 11 }],
    ["205", { rating: "8.4" }],
  ];

  for (const [id, overrides] of invalidCases) {
    await assertFails(
      setDoc(
        watchRef(db, "alice", id),
        validPayload(id, overrides)
      )
    );
  }
});

test("create rejects mismatched document ID and showId", async () => {
  const db = testEnv.authenticatedContext("alice").firestore();

  await assertFails(
    setDoc(
      watchRef(db, "alice", "301"),
      validPayload("999")
    )
  );
});

test("create rejects client-controlled timestamps", async () => {
  const db = testEnv.authenticatedContext("alice").firestore();
  const clientTimestamp = Timestamp.fromMillis(1000);

  await assertFails(
    setDoc(
      watchRef(db, "alice", "401"),
      validPayload("401", { createdAt: clientTimestamp })
    )
  );

  await assertFails(
    setDoc(
      watchRef(db, "alice", "402"),
      validPayload("402", { updatedAt: clientTimestamp })
    )
  );
});

test("update rejects invalid values and immutable field changes", async () => {
  await seedDoc("alice", "501");

  const db = testEnv.authenticatedContext("alice").firestore();
  const ref = watchRef(db, "alice", "501");

  const invalidUpdates = [
    { status: "invalid_status" },
    { note: "x".repeat(2001) },
    { rating: -1 },
    { rating: 11 },
    { rating: "8.4" },
    { showId: "999" },
    { createdAt: Timestamp.fromMillis(1000) },
    { updatedAt: Timestamp.fromMillis(0) },
    { unexpectedField: true },
  ];

  for (const changes of invalidUpdates) {
    const payload = { ...changes };

    if (!Object.prototype.hasOwnProperty.call(payload, "updatedAt")) {
      payload.updatedAt = serverTimestamp();
    }

    await assertFails(updateDoc(ref, payload));
  }
});

