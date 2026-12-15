import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/order_item_model.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/data/models/user_model.dart';
import 'package:yas_martix/core/data/repositories/address/address_repository.dart';
import 'package:yas_martix/core/data/repositories/order/order_repository.dart';
import 'package:yas_martix/core/data/repositories/firestore_shop_repository.dart';
import 'package:yas_martix/core/data/repositories/user/user_repository.dart';

import '../helpers/fake_backend.dart';
import '../widgets/widget_test_helpers.dart';

void main() {
  group("FirestoreShopRepository", () {
    test("an empty Firestore shows the bundled sample catalogue", () async {
      final repo = FirestoreShopRepository(
        db: FakeFirebaseFirestore(),
        fallback: FakeShopRepository(),
      );
      final sample = await FakeShopRepository().fetchCatalog();
      final data = await repo.fetchCatalog();

      expect(data.products.length, sample.products.length);
    });

    test("reads every collection once and uses document ids", () async {
      final db = FakeFirebaseFirestore();
      final sample = await FakeShopRepository().fetchCatalog();
      // What the admin panel's import writes.
      for (final c in sample.categories) {
        await db.collection("categories").doc(c.id).set(c.toJson());
      }
      for (final b in sample.brands) {
        await db.collection("brands").doc(b.id).set(b.toJson());
      }
      final first = sample.products.first;
      await db.collection("products").doc(first.id).set(first.toJson());

      final data = await FirestoreShopRepository(
        db: db,
        fallback: FakeShopRepository(),
      ).fetchCatalog();

      expect(data.products.single.id, first.id);
      expect(data.products.single.finalPrice, first.finalPrice);
      expect(data.products.single.images, first.images);
      expect(data.brands.length, sample.brands.length);
      expect(
        data.categories.map((c) => c.id),
        contains(first.categoryIds.first),
      );
      expect(data.reviews, isNotEmpty, reason: "reviews still bundled");
    });
  });

  group("FirestoreUserRepository", () {
    late FakeFirebaseFirestore db;
    late FirestoreUserRepository repo;
    const user = UserModel(
      id: "u1",
      firstName: "Sara",
      lastName: "Ali",
      userName: "sara",
      email: "sara@mail.com",
      phoneNumber: "01011112222",
    );

    setUp(() {
      db = FakeFirebaseFirestore();
      repo = FirestoreUserRepository(db: db);
    });

    test("saves the profile without any role field", () async {
      await repo.saveUser(user);
      final data = (await db.collection("users").doc("u1").get()).data()!;

      expect(data.containsKey("role"), isFalse);
      expect(data.containsKey("createdAt"), isTrue);
      expect((await repo.fetchUser("u1"))!.fullName, "Sara Ali");
    });

    test("a missing profile is null, not a crash", () async {
      expect(await repo.fetchUser("nobody"), isNull);
    });

    test("only profile fields can be updated, trimmed", () async {
      await repo.saveUser(user);
      await repo.updateFields("u1", {"phoneNumber": " 0109 "});

      expect((await repo.fetchUser("u1"))!.phoneNumber, "0109");
      expect(
        () => repo.updateFields("u1", {"role": "admin"}),
        throwsArgumentError,
      );
      expect(
        () => repo.updateFields("u1", {"email": "x@mail.com"}),
        throwsArgumentError,
      );
    });

    test("an older profile with extra fields still loads", () async {
      await db.collection("users").doc("old").set({
        "firstName": "Yassin",
        "lastName": "Abaker",
        "email": "y@mail.com",
        "profilePicture": "",
        "id": "old",
      });
      final loaded = (await repo.fetchUser("old"))!;

      expect(loaded.fullName, "Yassin Abaker");
      expect(loaded.phoneNumber, "");
    });
  });

  group("FirestoreAddressRepository", () {
    test("a new address is the only selected one", () async {
      final db = FakeFirebaseFirestore();
      final repo = FirestoreAddressRepository(db: db);
      final first = await repo.add("u1", demoAddresses[0]);
      final second = await repo.add("u1", demoAddresses[1]);

      final result = await repo.fetch("u1");
      expect(result.addresses.map((a) => a.id), [first.id, second.id]);
      expect(result.selectedId, second.id);

      await repo.select("u1", first.id);
      expect((await repo.fetch("u1")).selectedId, first.id);
      final selectedCount =
          (await db
                  .collection("users/u1/addresses")
                  .where("selected", isEqualTo: true)
                  .get())
              .size;
      expect(selectedCount, 1);
    });

    test("users never see each other's addresses", () async {
      final repo = FirestoreAddressRepository(db: FakeFirebaseFirestore());
      await repo.add("u1", demoAddresses[0]);
      expect((await repo.fetch("u2")).addresses, isEmpty);
    });
  });

  group("FirestoreOrderRepository", () {
    OrderModel order(String uid, double subtotal) => OrderModel(
      userId: uid,
      items: const [
        OrderItemModel(
          productId: "p1",
          title: "Shoe",
          image: "a.png",
          brandId: "nike",
          quantity: 2,
          unitPrice: 50,
        ),
      ],
      address: demoAddresses.first,
      paymentMethod: PaymentMethod.visa,
      subtotal: subtotal,
      shippingFee: 10,
      taxFee: 5,
      orderDate: DateTime.now(),
    );

    test("saves the fields the security rules expect", () async {
      final db = FakeFirebaseFirestore();
      final saved = await FirestoreOrderRepository(
        db: db,
      ).placeOrder(order("u1", 100));
      final data = (await db.collection("orders").doc(saved.id).get()).data()!;

      expect(data.keys.toSet(), {
        "userId",
        "items",
        "address",
        "paymentMethod",
        "subtotal",
        "shippingFee",
        "taxFee",
        "discount",
        "total",
        "status",
        "orderDate",
      });
      expect(data["status"], "pending");
      expect(data["total"], 115);
      expect(saved.number, "#${saved.id.substring(0, 6).toUpperCase()}");
    });

    test("loads only the user's orders, newest first", () async {
      final db = FakeFirebaseFirestore();
      final repo = FirestoreOrderRepository(db: db);
      await repo.placeOrder(order("u1", 100));
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await repo.placeOrder(order("u1", 200));
      await repo.placeOrder(order("u2", 300));

      final orders = await repo.fetchUserOrders("u1");
      expect(orders.length, 2);
      expect(orders.first.subtotal, 200);
      expect(orders.first.items.single.unitPrice, 50);
    });
  });
}
