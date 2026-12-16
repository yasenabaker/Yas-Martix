import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/demo/demo_data.dart';
import 'package:yas_martix/core/data/models/coupon_model.dart';
import 'package:yas_martix/core/data/models/media_model.dart';
import 'package:yas_martix/core/data/models/order_item_model.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/data/models/store_page.dart';
import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';
import 'package:yas_martix/core/data/repositories/coupon/coupon_repository.dart';
import 'package:yas_martix/core/data/repositories/firestore_shop_repository.dart';
import 'package:yas_martix/core/data/repositories/media/media_repository.dart';
import 'package:yas_martix/core/data/repositories/pages/store_pages_repository.dart';
import 'package:yas_martix/core/data/repositories/settings/settings_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

import '../helpers/fake_backend.dart';
import '../widgets/widget_test_helpers.dart';

OrderModel sampleOrder({required String productId, required int quantity}) =>
    OrderModel(
      id: "o1",
      userId: "sara",
      items: [
        OrderItemModel(
          productId: productId,
          title: "Shoe",
          image: "a.png",
          brandId: "nike",
          quantity: quantity,
          unitPrice: 50,
        ),
      ],
      address: demoAddresses.first,
      paymentMethod: PaymentMethod.visa,
      subtotal: 50.0 * quantity,
      shippingFee: 10,
      taxFee: 5,
      orderDate: DateTime(2026, 12, 16),
    );

/// The Firestore implementations behind the admin panel and the app,
/// on an in-memory Firestore: the same queries the real database runs.
void main() {
  group("FirestoreShopRepository (security: what customers see)", () {
    test("only published products and switched-on banners are read", () async {
      final db = FakeFirebaseFirestore();
      final sample = await FakeShopRepository().fetchCatalog();
      for (final (i, p) in sample.products.take(3).indexed) {
        await db.collection("products").doc(p.id).set({
          ...p.toJson(),
          "isPublished": i != 1,
        });
      }
      await db.collection("banners").doc("on").set({
        "image": "a.png",
        "target": "",
        "active": true,
      });
      await db.collection("banners").doc("off").set({
        "image": "b.png",
        "target": "",
        "active": false,
      });
      final data = await FirestoreShopRepository(
        db: db,
        fallback: FakeShopRepository(),
      ).fetchCatalog();
      expect(data.products.length, 2);
      expect(data.products.every((p) => p.isPublished), isTrue);
      expect(data.banners.map((b) => b.id), ["on"]);
    });
  });

  group("FirestoreAdminRepository", () {
    test("demo data goes in and comes out, the rest stays", () async {
      final db = FakeFirebaseFirestore();
      final repo = FirestoreAdminRepository(db: db);
      // Things the store made itself.
      await db.collection("products").doc("real-1").set({"title": "Real"});
      await db.collection("banners").doc("real-b").set({"image": "x.png"});
      await db.collection("media").doc("17000-abc").set({"url": "https://x"});

      final sample = await FakeShopRepository().fetchCatalog();
      final demo = DemoData.build(sample, now: DateTime(2026, 12, 16));
      await repo.loadDemoData(demo);

      Future<int> count(String c) async =>
          (await db.collection(c).get()).docs.length;
      expect(await count("users"), demo.customers.length);
      expect(await count("orders"), demo.orders.length);
      expect(await count("products"), demo.products.length + 1);
      expect(await count("banners"), demo.banners.length + 1);
      expect(await count("media"), demo.media.length + 1);
      final user = await db
          .collection("users")
          .doc(demo.customers.first.user.id)
          .get();
      expect(user.data()!["profilePicture"], demo.customers.first.user.image);
      expect(user.data()!["isDemo"], isTrue);

      // Loading twice overwrites instead of doubling (APP-46).
      await repo.loadDemoData(demo);
      expect(await count("banners"), demo.banners.length + 1);

      await repo.removeDemoData();
      expect(await count("users"), 0);
      expect(await count("orders"), 0);
      expect((await db.collection("products").get()).docs.map((d) => d.id), [
        "real-1",
      ]);
      expect((await db.collection("banners").get()).docs.map((d) => d.id), [
        "real-b",
      ]);
      expect((await db.collection("media").get()).docs.map((d) => d.id), [
        "17000-abc",
      ]);
    });

    test("confirming an order takes stock; cancelling puts it back", () async {
      final db = FakeFirebaseFirestore();
      final repo = FirestoreAdminRepository(db: db);
      final sample = await FakeShopRepository().fetchCatalog();
      final product = sample.products.firstWhere((p) => !p.isVariable);
      await db.collection("products").doc(product.id).set({
        ...product.toJson(),
        "stock": 5,
        "soldQuantity": 0,
      });
      final order = sampleOrder(productId: product.id, quantity: 2);
      await db.collection("orders").doc(order.id).set(order.toJson());

      final confirmed = await repo.updateOrderStatus(
        order,
        OrderStatus.processing,
      );
      expect(confirmed.status, OrderStatus.processing);
      var stored = (await db.collection("products").doc(product.id).get())
          .data()!;
      expect(stored["stock"], 3);
      expect(stored["soldQuantity"], 2);

      await repo.updateOrderStatus(confirmed, OrderStatus.cancelled);
      stored = (await db.collection("products").doc(product.id).get()).data()!;
      expect(stored["stock"], 5);
      expect(stored["soldQuantity"], 0);
    });

    test(
      "an order larger than the stock is refused and changes nothing",
      () async {
        final db = FakeFirebaseFirestore();
        final repo = FirestoreAdminRepository(db: db);
        final sample = await FakeShopRepository().fetchCatalog();
        final product = sample.products.firstWhere((p) => !p.isVariable);
        await db.collection("products").doc(product.id).set({
          ...product.toJson(),
          "stock": 1,
        });
        final order = sampleOrder(productId: product.id, quantity: 3);
        await db.collection("orders").doc(order.id).set(order.toJson());
        await expectLater(
          repo.updateOrderStatus(order, OrderStatus.processing),
          throwsA(isA<AppException>()),
        );
        final stored = await db.collection("orders").doc(order.id).get();
        expect(stored.data()!["status"], "pending");
      },
    );

    test("only admins count as admins", () async {
      final db = FakeFirebaseFirestore();
      await db.collection("users").doc("boss").set({"role": "admin"});
      await db.collection("users").doc("sara").set({"firstName": "Sara"});
      final repo = FirestoreAdminRepository(db: db);
      expect(await repo.isAdmin("boss"), isTrue);
      expect(await repo.isAdmin("sara"), isFalse);
      expect(await repo.isAdmin("nobody"), isFalse);
      // Admins are not listed as customers.
      expect((await repo.fetchCustomers()).map((c) => c.user.id), ["sara"]);
    });
  });

  group("Coupons", () {
    test("a code is found whatever its case; duplicates are refused", () async {
      final db = FakeFirebaseFirestore();
      final admin = FirestoreCouponAdminRepository(db: db);
      await admin.create(
        const CouponModel(code: "EID50", type: CouponType.fixed, value: 50),
      );
      await expectLater(
        admin.create(
          const CouponModel(code: "EID50", type: CouponType.fixed, value: 10),
        ),
        throwsA(isA<AppException>()),
      );
      final app = FirestoreCouponRepository(db: db);
      expect((await app.find(" eid50 "))!.value, 50);
      expect(await app.find("NOPE"), isNull);
      expect(await app.find("a/b"), isNull, reason: "no path tricks");
    });
  });

  group("Settings and store pages", () {
    test("settings save and read back, logo included", () async {
      final db = FakeFirebaseFirestore();
      final repo = FirestoreSettingsRepository(db: db);
      expect((await repo.fetch()).taxRate, 10, reason: "defaults first");
      const url =
          "https://res.cloudinary.com/inazwvpv/image/upload/v1/yas-martix/app/l.png";
      await repo.save(
        const StoreSettings(storeName: "Yas", taxRate: 14, logo: url),
      );
      final back = await repo.fetch();
      expect(back.taxRate, 14);
      expect(back.logo, url);
    });

    test("pages read their default until saved", () async {
      final db = FakeFirebaseFirestore();
      final repo = FirestoreStorePagesRepository(db: db);
      expect(
        (await repo.fetch("privacy")).body,
        StorePage.defaults["privacy"]!.body,
      );
      await repo.save(
        const StorePage(
          id: "privacy",
          title: "Privacy",
          body: "Our own privacy text for the store.",
        ),
      );
      final saved = await repo.fetch("privacy");
      expect(saved.body, "Our own privacy text for the store.");
      expect(saved.updatedAt, isNotNull);
    });
  });

  group("CloudinaryMediaRepository", () {
    test("pages a folder 20 at a time, newest first", () async {
      final db = FakeFirebaseFirestore();
      final repo = CloudinaryMediaRepository(db: db);
      for (var i = 0; i < 25; i++) {
        final id = CloudinaryMediaRepository.newId(
          DateTime(2026, 12, 1).add(Duration(minutes: i)),
        );
        await db
            .collection("media")
            .doc(id)
            .set(
              MediaModel(
                url: "https://res.cloudinary.com/x/image/upload/$i.png",
                folder: MediaFolder.products,
                name: "p$i.png",
              ).toJson(),
            );
      }
      await db
          .collection("media")
          .doc("other")
          .set(
            const MediaModel(
              url: "https://res.cloudinary.com/x/image/upload/b.png",
              folder: MediaFolder.brands,
              name: "b.png",
            ).toJson(),
          );
      final first = await repo.fetchPage(MediaFolder.products);
      expect(first.length, 20);
      expect(first.first.name, "p24.png", reason: "newest first");
      final next = await repo.fetchPage(
        MediaFolder.products,
        afterId: first.last.id,
      );
      expect(next.length, 5);
      expect(next.last.name, "p0.png");
    });

    test("uploads with the preset and folder, records the link", () async {
      final db = FakeFirebaseFirestore();
      late http.BaseRequest sent;
      final client = MockClient.streaming((request, _) async {
        sent = request;
        return http.StreamedResponse(
          Stream.value(
            utf8.encode(
              jsonEncode({
                "secure_url":
                    "https://res.cloudinary.com/inazwvpv/image/upload/v1/a.png",
                "bytes": 1234,
                "width": 10,
                "height": 20,
              }),
            ),
          ),
          200,
        );
      });
      final repo = CloudinaryMediaRepository(db: db, client: client);
      final item = await repo.upload(
        bytes: Uint8List(1234),
        name: "a.png",
        folder: MediaFolder.brands,
      );
      final fields = (sent as http.MultipartRequest).fields;
      expect(fields["folder"], "yas-martix/brands");
      expect(fields.containsKey("api_key"), isFalse, reason: "no secrets");
      expect(item.width, 10);
      final doc = await db.collection("media").doc(item.id).get();
      expect(doc.data()!["url"], item.url);
      expect(doc.data()!["createdAt"], isA<Timestamp>());
    });

    test("a refused or wrong file is reported, nothing recorded", () async {
      final db = FakeFirebaseFirestore();
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({
            "error": {"message": "Upload preset not found"},
          }),
          400,
        ),
      );
      final repo = CloudinaryMediaRepository(db: db, client: client);
      await expectLater(
        repo.upload(
          bytes: Uint8List(10),
          name: "a.png",
          folder: MediaFolder.brands,
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.message,
            "message",
            "Upload preset not found",
          ),
        ),
      );
      await expectLater(
        repo.upload(
          bytes: Uint8List(10),
          name: "virus.exe",
          folder: MediaFolder.brands,
        ),
        throwsA(isA<AppException>()),
      );
      expect((await db.collection("media").get()).docs, isEmpty);
    });
  });
}
