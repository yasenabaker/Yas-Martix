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
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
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

const as = (uid, email = `${uid}@mail.com`, verified = true) =>
  env.authenticatedContext(uid, { email, email_verified: verified }).firestore();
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
    await setDoc(doc(db, "products/p1"), product());
    // 5% tax and 10 shipping; YAS10 takes 10% off.
    await setDoc(doc(db, "settings/store"),
      { storeName: "Yas Martix", taxRate: 5, shippingFee: 10, freeShippingOver: 1000 });
    await setDoc(doc(db, "coupons/YAS10"),
      { type: "percent", value: 10, minimumOrder: 0, active: true, expiresAt: null });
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

  test("a profile picture must be a Cloudinary https link", async () => {
    const ok = "https://res.cloudinary.com/inazwvpv/image/upload/v1/yas-martix/users/a.png";
    await assertSucceeds(updateDoc(doc(as("alice"), "users/alice"), { profilePicture: ok }));
    await assertFails(updateDoc(doc(as("alice"), "users/alice"), { profilePicture: "https://evil.com/a.png" }));
    await assertFails(updateDoc(doc(as("alice"), "users/alice"), { profilePicture: "http://res.cloudinary.com/x/image/upload/a.png" }));
    await assertFails(updateDoc(doc(as("alice"), "users/alice"), { profilePicture: ok + "x".repeat(500) }));
    await assertFails(updateDoc(doc(as("alice"), "users/boss"), { profilePicture: ok }));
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

  test("an admin creates single and variable products", async () => {
    await assertSucceeds(setDoc(doc(as("boss"), "products/p2"), product()));
    await assertSucceeds(setDoc(doc(as("boss"), "products/p3"), product({
      colors: ["Black"], sizes: ["EU 42"], stock: 4,
      variations: [{ color: "Black", size: "EU 42", stock: 4, price: 0, salePrice: 0, image: "" }],
    })));
  });

  test("a product with bad data is refused, even from an admin", async () => {
    const bad = [
      { title: "" }, { price: 0 }, { price: "50" }, { salePrice: 60 },
      { stock: -1 }, { stock: 2.5 }, { images: [] }, { categoryIds: [] },
      { isPublished: "yes" }, { variations: "none" }, { secret: true },
    ];
    for (const extra of bad) {
      await assertFails(setDoc(doc(as("boss"), "products/p9"), product(extra)));
    }
    await assertFails(updateDoc(doc(as("boss"), "products/p1"), { salePrice: 80 }));
  });
});

function product(extra = {}) {
  return {
    title: "Shoe", brandId: "nike", categoryIds: ["shoes"], price: 50, salePrice: 0,
    stock: 10, rating: 0, reviewsCount: 0, isFeatured: false, description: "",
    images: ["assets/images/products/NikeAirMax.png"], colors: [], sizes: [],
    variations: [], isPublished: true, soldQuantity: 0, ...extra,
  };
}

const address = (extra = {}) => ({
  name: "Sara Ali",
  phoneNumber: "01011112222",
  street: "12 Tahrir Street",
  postalCode: "11511",
  city: "Cairo",
  state: "Cairo",
  country: "Egypt",
  selected: true,
  createdAt: serverTimestamp(),
  ...extra,
});

const { selected: _s, createdAt: _c, ...orderAddress } = address();

const order = (uid, extra = {}) => ({
  userId: uid,
  items: [{ productId: "p1", title: "Shoe", image: "a.png", brandId: "nike",
            color: null, size: null, quantity: 2, unitPrice: 50 }],
  address: orderAddress,
  paymentMethod: "visa",
  subtotal: 100,
  shippingFee: 10,
  taxFee: 5,
  discount: 10,
  total: 105,
  status: "pending",
  orderDate: serverTimestamp(),
  couponCode: "YAS10",
  ...extra,
});

describe("addresses", () => {
  test("a user adds, reads, selects and deletes their own addresses", async () => {
    const ref = doc(as("alice"), "users/alice/addresses/a1");
    await assertSucceeds(setDoc(ref, address()));
    await assertSucceeds(getDoc(ref));
    await assertSucceeds(updateDoc(ref, { selected: false }));
    await assertSucceeds(deleteDoc(ref));
  });

  test("nobody else can read or add them", async () => {
    await assertSucceeds(setDoc(doc(as("alice"), "users/alice/addresses/a1"), address()));
    await assertFails(getDoc(doc(as("bob"), "users/alice/addresses/a1")));
    await assertFails(setDoc(doc(as("bob"), "users/alice/addresses/a2"), address()));
  });

  test("a saved address can only change its selected flag", async () => {
    const ref = doc(as("alice"), "users/alice/addresses/a1");
    await assertSucceeds(setDoc(ref, address()));
    await assertFails(updateDoc(ref, { street: "Somewhere else" }));
  });

  test("unknown or oversized fields are rejected", async () => {
    await assertFails(setDoc(doc(as("alice"), "users/alice/addresses/a1"), address({ hack: 1 })));
    await assertFails(
      setDoc(doc(as("alice"), "users/alice/addresses/a1"), address({ street: "x".repeat(151) })),
    );
  });
});

describe("orders", () => {
  test("a customer places an order for themselves", async () => {
    await assertSucceeds(setDoc(doc(as("alice"), "orders/o1"), order("alice")));
  });

  test("an unverified account can't order", async () => {
    await assertFails(setDoc(doc(as("alice", "alice@mail.com", false), "orders/u1"), order("alice")));
  });

  test("an order can't give itself a discount, skip tax or shipping", async () => {
    const free = { discount: 100, total: 15 };
    // Discount without a code, a made-up code, more than the code gives.
    await assertFails(setDoc(doc(as("alice"), "orders/x1"), order("alice", { ...free, couponCode: "" })));
    await assertFails(setDoc(doc(as("alice"), "orders/x2"), order("alice", { ...free, couponCode: "FREE100" })));
    await assertFails(setDoc(doc(as("alice"), "orders/x3"), order("alice", free)));
    // No code and no discount is fine.
    await assertSucceeds(setDoc(doc(as("alice"), "orders/x4"),
      order("alice", { couponCode: "", discount: 0, total: 115 })));
    // Tax and shipping must be the store's.
    await assertFails(setDoc(doc(as("alice"), "orders/x5"), order("alice", { taxFee: 0, total: 100 })));
    await assertFails(setDoc(doc(as("alice"), "orders/x6"), order("alice", { shippingFee: 0, total: 95 })));
    await assertFails(setDoc(doc(as("alice"), "orders/x7"), order("alice", { paymentMethod: "cash-on-moon" })));
  });

  test("an expired, switched-off or too-small-order code gives nothing", async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await setDoc(doc(db, "coupons/OLD10"), { type: "percent", value: 10, minimumOrder: 0, active: true,
        expiresAt: new Date(2020, 0, 1) });
      await setDoc(doc(db, "coupons/OFF10"), { type: "percent", value: 10, minimumOrder: 0, active: false,
        expiresAt: null });
      await setDoc(doc(db, "coupons/BIG10"), { type: "percent", value: 10, minimumOrder: 500, active: true,
        expiresAt: null });
    });
    for (const code of ["OLD10", "OFF10", "BIG10"]) {
      await assertFails(setDoc(doc(as("alice"), `orders/c-${code}`), order("alice", { couponCode: code })));
    }
  });

  test("free shipping applies above the store's amount", async () => {
    const big = { items: [{ productId: "p1", quantity: 20, unitPrice: 50 }], subtotal: 1000,
      shippingFee: 0, taxFee: 50, discount: 100, total: 950 };
    await assertSucceeds(setDoc(doc(as("alice"), "orders/f1"), order("alice", big)));
  });

  test("nobody places an order in someone else's name", async () => {
    await assertFails(setDoc(doc(as("bob"), "orders/o1"), order("alice")));
    await assertFails(setDoc(doc(guest(), "orders/o1"), order("alice")));
  });

  test("a new order cannot start as delivered or with a fake total", async () => {
    await assertFails(setDoc(doc(as("alice"), "orders/o1"), order("alice", { status: "delivered" })));
    await assertFails(setDoc(doc(as("alice"), "orders/o2"), order("alice", { total: 1 })));
    await assertFails(setDoc(doc(as("alice"), "orders/o3"), order("alice", { discount: 500, total: -385 })));
    await assertFails(setDoc(doc(as("alice"), "orders/o4"), order("alice", { items: [] })));
  });

  test("customers see only their own orders", async () => {
    await assertSucceeds(setDoc(doc(as("alice"), "orders/o1"), order("alice")));
    await assertSucceeds(getDoc(doc(as("alice"), "orders/o1")));
    await assertFails(getDoc(doc(as("bob"), "orders/o1")));
    await assertSucceeds(getDocs(query(collection(as("alice"), "orders"), where("userId", "==", "alice"))));
    await assertFails(getDocs(collection(as("alice"), "orders")));
  });

  test("a customer cannot change or delete an order", async () => {
    await assertSucceeds(setDoc(doc(as("alice"), "orders/o1"), order("alice")));
    await assertFails(updateDoc(doc(as("alice"), "orders/o1"), { status: "delivered" }));
    await assertFails(updateDoc(doc(as("alice"), "orders/o1"), { total: 0 }));
    await assertFails(deleteDoc(doc(as("alice"), "orders/o1")));
  });

  test("an admin reads all orders and changes only the status", async () => {
    await assertSucceeds(setDoc(doc(as("alice"), "orders/o1"), order("alice")));
    await assertSucceeds(getDocs(collection(as("boss"), "orders")));
    await assertSucceeds(updateDoc(doc(as("boss"), "orders/o1"), { status: "shipped" }));
    await assertFails(updateDoc(doc(as("boss"), "orders/o1"), { status: "lost" }));
    await assertFails(updateDoc(doc(as("boss"), "orders/o1"), { total: 0 }));
  });
});

describe("categories", () => {
  const category = (extra = {}) => ({
    name: "Shoes",
    image: "assets/icons/categories/icons8-shoes-64.png",
    banner: "",
    isFeatured: true,
    parentId: "",
    createdAt: serverTimestamp(),
    ...extra,
  });

  test("an admin creates, edits and deletes a category", async () => {
    const ref = doc(as("boss"), "categories/c1");
    await assertSucceeds(setDoc(ref, category()));
    await assertSucceeds(updateDoc(ref, { name: "Sneakers", updatedAt: serverTimestamp() }));
    await assertSucceeds(deleteDoc(ref));
  });

  test("a customer cannot create or delete one", async () => {
    await assertFails(setDoc(doc(as("alice"), "categories/c1"), category()));
    await env.withSecurityRulesDisabled((ctx) =>
      setDoc(doc(ctx.firestore(), "categories/c2"), category()),
    );
    await assertFails(deleteDoc(doc(as("alice"), "categories/c2")));
  });

  test("even an admin cannot save a broken category", async () => {
    await assertFails(setDoc(doc(as("boss"), "categories/c1"), category({ name: "" })));
    await assertFails(setDoc(doc(as("boss"), "categories/c1"), category({ isFeatured: "yes" })));
    await assertFails(setDoc(doc(as("boss"), "categories/c1"), category({ price: 5 })));
    await assertFails(setDoc(doc(as("boss"), "categories/c1"), category({ name: "x".repeat(51) })));
  });
});

describe("brands", () => {
  const brand = (extra = {}) => ({
    name: "Nike",
    image: "assets/icons/brands/nike.png",
    isFeatured: true,
    categoryIds: ["shoes", "sports"],
    createdAt: serverTimestamp(),
    ...extra,
  });

  test("an admin creates, edits and deletes a brand", async () => {
    const ref = doc(as("boss"), "brands/b1");
    await assertSucceeds(setDoc(ref, brand()));
    await assertSucceeds(updateDoc(ref, { categoryIds: ["shoes"], updatedAt: serverTimestamp() }));
    await assertSucceeds(deleteDoc(ref));
  });

  test("a customer cannot change brands", async () => {
    await assertFails(setDoc(doc(as("alice"), "brands/b1"), brand()));
  });

  test("even an admin cannot save a broken brand", async () => {
    await assertFails(setDoc(doc(as("boss"), "brands/b1"), brand({ name: "" })));
    await assertFails(setDoc(doc(as("boss"), "brands/b1"), brand({ categoryIds: "shoes" })));
    await assertFails(setDoc(doc(as("boss"), "brands/b1"), brand({ rating: 5 })));
  });
});

describe("everything else", () => {
  test("unknown collections are closed", async () => {
    await assertFails(setDoc(doc(as("alice"), "secrets/x"), { a: 1 }));
    await assertFails(getDoc(doc(as("boss"), "secrets/x")));
  });
});

describe("banners", () => {
  const banner = (extra = {}) => ({
    image: "assets/images/banners/banner_2.jpg", target: "brand:nike", active: true, ...extra,
  });

  test("anyone reads banners; only an admin writes valid ones", async () => {
    await assertSucceeds(setDoc(doc(as("boss"), "banners/b1"), banner()));
    await assertSucceeds(getDoc(doc(guest(), "banners/b1")));
    await assertFails(setDoc(doc(as("alice"), "banners/b2"), banner()));
    await assertFails(setDoc(doc(as("boss"), "banners/b3"), banner({ image: "" })));
    await assertFails(setDoc(doc(as("boss"), "banners/b3"), banner({ active: "yes" })));
    await assertFails(setDoc(doc(as("boss"), "banners/b3"), banner({ script: "x" })));
    await assertSucceeds(deleteDoc(doc(as("boss"), "banners/b1")));
  });
});

describe("coupons", () => {
  const coupon = (extra = {}) => ({
    type: "percent", value: 10, minimumOrder: 0, active: true, expiresAt: null, ...extra,
  });

  test("an admin makes valid codes; a customer reads one but can't list", async () => {
    await assertSucceeds(setDoc(doc(as("boss"), "coupons/EID25"), coupon()));
    await assertSucceeds(getDoc(doc(as("alice"), "coupons/EID25")));
    await assertFails(getDocs(collection(as("alice"), "coupons")));
    await assertSucceeds(getDocs(collection(as("boss"), "coupons")));
    await assertFails(setDoc(doc(as("alice"), "coupons/FREE"), coupon()));
  });

  test("bad codes are refused, even from an admin", async () => {
    await assertFails(setDoc(doc(as("boss"), "coupons/ab"), coupon()));
    await assertFails(setDoc(doc(as("boss"), "coupons/HALF"), coupon({ value: 95 })));
    await assertFails(setDoc(doc(as("boss"), "coupons/ZERO"), coupon({ value: 0 })));
    await assertFails(setDoc(doc(as("boss"), "coupons/ODD"), coupon({ type: "free" })));
    await assertSucceeds(setDoc(doc(as("boss"), "coupons/MINUS15"), coupon({ type: "fixed", value: 150 })));
  });
});

describe("media", () => {
  const media = (extra = {}) => ({
    url: "https://res.cloudinary.com/demo/image/upload/v1/yas-martix/products/shoe.png",
    folder: "products", name: "shoe.png", bytes: 120000, width: 800, height: 800, ...extra,
  });

  test("only an admin lists and adds Cloudinary links", async () => {
    await assertSucceeds(setDoc(doc(as("boss"), "media/m1"), media()));
    await assertSucceeds(getDocs(collection(as("boss"), "media")));
    await assertFails(getDocs(collection(as("alice"), "media")));
    await assertFails(setDoc(doc(as("alice"), "media/m2"), media()));
    await assertFails(setDoc(doc(as("boss"), "media/m3"), media({ url: "https://evil.example/x.png" })));
    await assertFails(setDoc(doc(as("boss"), "media/m3"), media({ bytes: 9000000 })));
    await assertFails(updateDoc(doc(as("boss"), "media/m1"), { name: "x" }));
    await assertSucceeds(deleteDoc(doc(as("boss"), "media/m1")));
  });
});

describe("settings", () => {
  const settings = (extra = {}) => ({
    storeName: "Yas Martix", taxRate: 14, shippingFee: 50, freeShippingOver: 1000, ...extra,
  });

  test("everyone reads the store settings; only an admin writes valid ones", async () => {
    await assertSucceeds(setDoc(doc(as("boss"), "settings/store"), settings()));
    await assertSucceeds(getDoc(doc(guest(), "settings/store")));
    await assertFails(setDoc(doc(as("alice"), "settings/store"), settings({ taxRate: 0 })));
    await assertFails(setDoc(doc(as("boss"), "settings/store"), settings({ taxRate: 50 })));
    await assertFails(setDoc(doc(as("boss"), "settings/other"), settings()));
    await assertFails(setDoc(doc(as("boss"), "settings/store"), settings({ shippingFee: -1 })));
    await assertSucceeds(setDoc(doc(as("boss"), "settings/store"),
      settings({ logo: "https://res.cloudinary.com/inazwvpv/image/upload/v1/yas-martix/app/l.png" })));
    await assertSucceeds(setDoc(doc(as("boss"), "settings/store"), settings({ logo: "" })));
    await assertFails(setDoc(doc(as("boss"), "settings/store"), settings({ logo: "https://evil.com/l.png" })));
  });
});

describe("hidden catalogue", () => {
  test("hidden products and switched-off banners are only for admins", async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await setDoc(doc(db, "products/hidden"), product({ isPublished: false }));
      await setDoc(doc(db, "banners/on"), { image: "a.png", target: "", active: true });
      await setDoc(doc(db, "banners/off"), { image: "a.png", target: "", active: false });
    });
    await assertSucceeds(getDoc(doc(guest(), "products/p1")));
    await assertFails(getDoc(doc(guest(), "products/hidden")));
    await assertSucceeds(getDoc(doc(as("boss"), "products/hidden")));
    await assertSucceeds(getDocs(query(collection(guest(), "products"), where("isPublished", "==", true))));
    await assertFails(getDocs(collection(guest(), "products")));
    await assertSucceeds(getDoc(doc(guest(), "banners/on")));
    await assertFails(getDoc(doc(guest(), "banners/off")));
    await assertSucceeds(getDocs(query(collection(guest(), "banners"), where("active", "==", true))));
  });
});

describe("store pages", () => {
  test("everyone reads; only an admin writes the five pages", async () => {
    const page = { title: "Privacy Policy", body: "# What we collect\nYour name and address." };
    await assertSucceeds(setDoc(doc(as("boss"), "pages/privacy"), page));
    await assertSucceeds(getDoc(doc(guest(), "pages/privacy")));
    await assertFails(setDoc(doc(as("alice"), "pages/privacy"), page));
    await assertFails(setDoc(doc(as("boss"), "pages/blog"), page));
    await assertFails(setDoc(doc(as("boss"), "pages/terms"), { ...page, title: "" }));
    await assertFails(setDoc(doc(as("boss"), "pages/terms"), { ...page, extra: 1 }));
    await assertFails(setDoc(doc(as("boss"), "pages/terms"), { ...page, body: "x".repeat(20001) }));
  });
});

describe("demo data", () => {
  const demoUser = { firstName: "Mona", lastName: "Adel", userName: "mona", email: "mona@demo.yasmartix.com",
    phoneNumber: "01012345678", createdAt: new Date(2026, 10, 1), isDemo: true };
  const address = { name: "Mona Adel", phoneNumber: "01012345678", street: "1 St", postalCode: "11", city: "Giza",
    state: "Giza", country: "Egypt", selected: true, createdAt: new Date(), isDemo: true };
  const order = (extra = {}) => ({
    userId: "demo-customer-01", items: [{ productId: "p1", quantity: 1, unitPrice: 50 }], address,
    paymentMethod: "visa", subtotal: 50, shippingFee: 5, taxFee: 5, discount: 0, total: 60,
    status: "delivered", orderDate: new Date(2026, 9, 1), isDemo: true, ...extra,
  });

  test("an admin adds and removes demo customers, addresses and orders", async () => {
    const boss = as("boss");
    await assertSucceeds(setDoc(doc(boss, "users/demo-customer-01"), demoUser));
    await assertSucceeds(setDoc(doc(boss, "users/demo-customer-01/addresses/home"), address));
    await assertSucceeds(setDoc(doc(boss, "orders/demo-order-001"), order()));
    await assertSucceeds(getDocs(query(collection(boss, "orders"), where("isDemo", "==", true))));
    await assertSucceeds(deleteDoc(doc(boss, "users/demo-customer-01/addresses/home")));
    await assertSucceeds(deleteDoc(doc(boss, "users/demo-customer-01")));
  });

  test("a demo customer may use a bundled avatar, nothing else", async () => {
    await assertSucceeds(setDoc(doc(as("boss"), "users/demo-customer-02"),
      { ...demoUser, profilePicture: "assets/images/user/avatars/avatar_02.png" }));
    await assertFails(setDoc(doc(as("boss"), "users/demo-customer-03"),
      { ...demoUser, profilePicture: "https://evil.com/a.png" }));
    await assertFails(setDoc(doc(as("boss"), "users/demo-customer-04"),
      { ...demoUser, profilePicture: "assets/../secret.png" }));
    // A real customer can't point their picture at a bundled file.
    await assertFails(updateDoc(doc(as("alice"), "users/alice"),
      { profilePicture: "assets/images/user/avatars/avatar_02.png" }));
  });

  test("demo media may point at bundled files, only with demo ids", async () => {
    const m = { url: "assets/images/products/NikeAirMax.png", folder: "products", name: "NikeAirMax.png",
      bytes: 1000, width: 100, height: 100 };
    await assertSucceeds(setDoc(doc(as("boss"), "media/demo-media-001"), m));
    await assertFails(setDoc(doc(as("boss"), "media/123-abc"), m));
    await assertFails(setDoc(doc(as("alice"), "media/demo-media-002"), m));
    await assertFails(setDoc(doc(as("boss"), "media/demo-media-003"), { ...m, url: "assets/../x.png" }));
    await assertFails(setDoc(doc(as("boss"), "media/demo-media-004"), { ...m, url: "https://evil.com/a.png" }));
  });

  test("demo products and banners use demo ids and valid data", async () => {
    const product = { title: "Demo Shoe", brandId: "nike", categoryIds: ["shoes"], price: 100, salePrice: 0,
      stock: 3, rating: 4, reviewsCount: 2, isFeatured: false, description: "Nice.", images: ["assets/images/products/NikeAirMax.png"],
      colors: [], sizes: [], variations: [], isPublished: true, soldQuantity: 0 };
    await assertSucceeds(setDoc(doc(as("boss"), "products/demo-product-01"), product));
    await assertSucceeds(deleteDoc(doc(as("boss"), "products/demo-product-01")));
    await assertFails(setDoc(doc(as("alice"), "products/demo-product-02"), product));
    await assertSucceeds(setDoc(doc(as("boss"), "banners/demo-banner-1"),
      { image: "assets/images/banners/banner_2.jpg", target: "all-products", active: true }));
  });

  test("demo writes are refused for real ids, non-admins and bad totals", async () => {
    await assertFails(setDoc(doc(as("boss"), "users/alice"), demoUser));
    await assertFails(setDoc(doc(as("alice"), "users/demo-x"), demoUser));
    await assertFails(setDoc(doc(as("boss"), "users/demo-x"), { ...demoUser, role: "admin" }));
    await assertFails(setDoc(doc(as("boss"), "orders/o9"), order({ userId: "alice" })));
    await assertFails(setDoc(doc(as("boss"), "orders/o9"), order({ total: 1 })));
    await assertFails(setDoc(doc(as("alice"), "orders/o9"), order()));
    await assertFails(deleteDoc(doc(as("boss"), "users/alice")));
  });
});
