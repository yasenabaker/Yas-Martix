import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/demo/demo_data.dart';
import 'package:yas_martix/core/data/models/order_stock.dart';
import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/core/data/models/media_model.dart';
import 'package:yas_martix/core/data/models/user_model.dart';
import 'package:yas_martix/core/data/repositories/media/media_repository.dart';
import 'package:yas_martix/core/utils/validators/validation.dart';

import '../helpers/fake_backend.dart';
import '../widgets/widget_test_helpers.dart';

void main() {
  test("every demo order shows its own number", () async {
    final catalog = await FakeShopRepository().fetchCatalog();
    final demo = DemoData.build(catalog, now: DateTime(2026, 12, 16));
    final numbers = {for (final o in demo.orders) o.number};
    expect(numbers.length, demo.orders.length);
    expect(numbers, contains("#DEMO-001"));
  });

  test("demo products, banners and pictures are complete", () async {
    final catalog = await FakeShopRepository().fetchCatalog();
    final demo = DemoData.build(catalog, now: DateTime(2026, 12, 16));
    // Enough products for more than one page of the tables.
    expect(demo.products.length, greaterThanOrEqualTo(25));
    expect(catalog.products.length + demo.products.length, greaterThan(30));
    expect({for (final p in demo.products) p.id}.length, demo.products.length);
    for (final p in demo.products) {
      expect(DemoData.isDemoId(p.id), isTrue);
      expect(p.description.length, greaterThan(40), reason: p.title);
      expect(p.salePrice < p.price, isTrue, reason: p.title);
      expect(
        File(p.images.single).existsSync(),
        isTrue,
        reason: p.images.single,
      );
    }
    expect(demo.products.where((p) => p.stock == 0), isNotEmpty);
    expect(demo.banners.length, 6);
    expect(demo.banners.where((b) => !b.active).length, 1);
    for (final b in demo.banners) {
      expect(DemoData.isDemoId(b.id), isTrue);
      expect(File(b.image).existsSync(), isTrue, reason: b.image);
    }
    // Every Media folder has pictures; Products needs "Load More".
    for (final folder in MediaFolder.values) {
      expect(
        demo.media.where((m) => m.folder == folder),
        isNotEmpty,
        reason: folder.name,
      );
    }
    expect(
      demo.media.where((m) => m.folder == MediaFolder.products).length,
      greaterThan(MediaRepository.pageSize),
    );
    for (final m in demo.media) {
      expect(DemoData.isDemoId(m.id), isTrue);
      expect(RegExp(r"^demo-media-[0-9]+$").hasMatch(m.id), isTrue);
      expect(File(m.url).lengthSync(), m.bytes, reason: m.url);
    }
    // Every customer has their own picture.
    final pictures = [for (final c in demo.customers) c.user.image];
    expect(pictures.toSet().length, demo.customers.length);
    for (final picture in pictures) {
      expect(UserModel.isDemoAvatar(picture), isTrue);
      expect(File(picture).existsSync(), isTrue, reason: picture);
    }
  });

  test("demo data is realistic and passes the store's own checks", () async {
    final catalog = await FakeShopRepository().fetchCatalog();
    final now = DateTime(2026, 12, 16, 12);
    final demo = DemoData.build(catalog, now: now);

    expect(demo.customers.length, 12);
    expect(demo.orders.length, 36);
    expect(demo.coupons.map((c) => c.code), contains("YAS10"));
    for (final c in demo.customers) {
      expect(DemoData.isDemoId(c.user.id), isTrue);
      expect(YValidator.validateEmail(c.user.email), isNull);
      expect(c.addresses, isNotEmpty);
    }
    final coupons = {for (final c in demo.coupons) c.code: c};
    for (final o in demo.orders) {
      expect(DemoData.isDemoId(o.id), isTrue);
      expect(o.orderDate.isBefore(now), isTrue);
      expect(o.items, isNotEmpty);
      expect(
        OrderPriceCheck.check(
          o,
          [...catalog.products, ...demo.products],
          coupons: coupons,
          settings: const StoreSettings(),
        ),
        isEmpty,
        reason: "order ${o.id}",
      );
    }
    final statuses = demo.orders.map((o) => o.status).toSet();
    expect(statuses.length, greaterThanOrEqualTo(4));
    expect(demo.orders.where((o) => o.couponCode.isNotEmpty), isNotEmpty);

    final admin = FakeAdminRepository(orders: demo.orders);
    admin.products.addAll(catalog.products);
    final delivered = demo.orders.firstWhere(
      (o) => o.status == OrderStatus.delivered,
    );
    await admin.updateOrderStatus(delivered, OrderStatus.cancelled);
    expect(
      admin.products.map((p) => p.stock),
      catalog.products.map((p) => p.stock),
      reason: "demo orders never move stock",
    );

    final again = DemoData.build(catalog, now: now);
    expect(
      again.orders.first.total,
      demo.orders.first.total,
      reason: "same catalogue, same data",
    );
  });
}
