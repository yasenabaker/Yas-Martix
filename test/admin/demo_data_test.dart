import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/demo/demo_data.dart';
import 'package:yas_martix/core/data/models/order_stock.dart';
import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/core/utils/validators/validation.dart';

import '../helpers/fake_backend.dart';
import '../widgets/widget_test_helpers.dart';

void main() {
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
          catalog.products,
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
