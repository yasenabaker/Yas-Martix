import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/core/data/models/user_model.dart';
import 'package:yas_martix/core/data/repositories/firestore_shop_repository.dart';
import 'package:yas_martix/core/data/repositories/user/user_repository.dart';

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
}
