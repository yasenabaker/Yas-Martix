// Security-rules tests on the local Firestore emulator (no real data touched).
// Run: npm test   (inside firestore_tests/)
import { readFileSync } from "node:fs";
import { after, before, beforeEach, describe, test } from "node:test";
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from "@firebase/rules-unit-testing";
import {
  deleteDoc,
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
  updateDoc,
} from "firebase/firestore";

let env;

const profile = (email) => ({
  firstName: "Sara",
  lastName: "Ali",
  userName: "sara",
  email,
  phoneNumber: "01011112222",
  createdAt: serverTimestamp(),
});

const as = (uid, email = `${uid}@mail.com`) =>
  env.authenticatedContext(uid, { email }).firestore();
const guest = () => env.unauthenticatedContext().firestore();

before(async () => {
  env = await initializeTestEnvironment({
    projectId: "demo-yas-martix",
    firestore: { rules: readFileSync("../firestore.rules", "utf8") },
  });
});

after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  // Seed with rules off: one customer, one admin, one product.
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, "users/alice"), { ...profile("alice@mail.com"), createdAt: new Date() });
    await setDoc(doc(db, "users/boss"), { ...profile("boss@mail.com"), role: "admin", createdAt: new Date() });
    await setDoc(doc(db, "products/p1"), { title: "Shoe", price: 50 });
  });
});

describe("users", () => {
  test("a user creates their own profile", async () => {
    await assertSucceeds(setDoc(doc(as("sara"), "users/sara"), profile("sara@mail.com")));
  });

  test("nobody can create a profile for someone else", async () => {
    await assertFails(setDoc(doc(as("sara"), "users/other"), profile("sara@mail.com")));
  });

  test("a user cannot make themselves admin when signing up", async () => {
    await assertFails(
      setDoc(doc(as("sara"), "users/sara"), { ...profile("sara@mail.com"), role: "admin" }),
    );
  });

  test("the profile email must match the signed-in email", async () => {
    await assertFails(setDoc(doc(as("sara"), "users/sara"), profile("fake@mail.com")));
  });

  test("oversized fields are rejected", async () => {
    await assertFails(
      setDoc(doc(as("sara"), "users/sara"), { ...profile("sara@mail.com"), firstName: "x".repeat(51) }),
    );
  });

  test("a user reads their own profile but not another's", async () => {
    await assertSucceeds(getDoc(doc(as("alice"), "users/alice")));
    await assertFails(getDoc(doc(as("alice"), "users/boss")));
    await assertFails(getDoc(doc(guest(), "users/alice")));
  });

  test("a user edits profile fields only", async () => {
    await assertSucceeds(updateDoc(doc(as("alice"), "users/alice"), { phoneNumber: "01099998888" }));
    await assertFails(updateDoc(doc(as("alice"), "users/alice"), { role: "admin" }));
    await assertFails(updateDoc(doc(as("alice"), "users/alice"), { email: "other@mail.com" }));
  });

  test("a user deletes only their own profile", async () => {
    await assertFails(deleteDoc(doc(as("alice"), "users/boss")));
    await assertSucceeds(deleteDoc(doc(as("alice"), "users/alice")));
  });

  test("an admin can read customers", async () => {
    await assertSucceeds(getDoc(doc(as("boss"), "users/alice")));
  });
});

describe("catalogue", () => {
  test("anyone can read products", async () => {
    await assertSucceeds(getDoc(doc(guest(), "products/p1")));
  });

  test("customers and guests cannot change products", async () => {
    await assertFails(updateDoc(doc(as("alice"), "products/p1"), { price: 1 }));
    await assertFails(setDoc(doc(guest(), "products/p2"), { title: "Free" }));
  });

  test("an admin can change products", async () => {
    await assertSucceeds(updateDoc(doc(as("boss"), "products/p1"), { price: 45 }));
  });
});

describe("everything else", () => {
  test("unknown collections are closed", async () => {
    await assertFails(setDoc(doc(as("alice"), "secrets/x"), { a: 1 }));
    await assertFails(getDoc(doc(as("boss"), "secrets/x")));
  });
});
