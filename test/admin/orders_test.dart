import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/admin/core/widgets/order_status_style.dart';
import 'package:yas_martix/admin/features/orders/cubit/order_details_cubit.dart';
import 'package:yas_martix/admin/features/orders/cubit/orders_cubit.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/coupon_model.dart';
import 'package:yas_martix/core/data/models/order_item_model.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/data/models/order_stock.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/models/product_variation_model.dart';
import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_backend.dart';
import 'admin_screens_test.dart' show close, pumpAdmin;

const _shirt = ProductModel(
  id: "shirt",
  title: "Linen Shirt",
  brandId: "zara",
  categoryIds: ["clothes"],
  price: 40,
  stock: 5,
  images: ["assets/images/products/NikeAirMax.png"],
);

const _shoe = ProductModel(
  id: "shoe",
  title: "Air Runner",
  brandId: "nike",
  categoryIds: ["shoes"],
  price: 100,
  stock: 3,
  images: ["assets/images/products/NikeAirMax.png"],
  colors: ["Black"],
  sizes: ["EU 42", "EU 43"],
  variations: [
    ProductVariationModel(color: "Black", size: "EU 42", stock: 2, price: 120),
    ProductVariationModel(color: "Black", size: "EU 43", stock: 1),
  ],
);

OrderModel _order({
  String id = "abc123xyz",
  OrderStatus status = OrderStatus.pending,
  int shirts = 2,
  int shoes = 1,
  double shoePrice = 120,
  String userId = "c1",
}) {
  final items = [
    if (shirts > 0)
      OrderItemModel(
        productId: "shirt",
        title: "Linen Shirt",
        image: "assets/images/products/NikeAirMax.png",
        brandId: "zara",
        quantity: shirts,
        unitPrice: 40,
      ),
    if (shoes > 0)
      OrderItemModel(
        productId: "shoe",
        title: "Air Runner",
        image: "assets/images/products/NikeAirMax.png",
        brandId: "nike",
        color: "Black",
        size: "EU 42",
        quantity: shoes,
        unitPrice: shoePrice,
      ),
  ];
  return OrderModel(
    id: id,
    userId: userId,
    items: items,
    address: demoAddresses.first,
    paymentMethod: PaymentMethod.visa,
    subtotal: items.fold(0, (sum, i) => sum + i.totalPrice),
    // The default store settings: $5 shipping, 10% tax.
    shippingFee: 5,
    taxFee: items.fold<double>(0, (sum, i) => sum + i.totalPrice) * 0.1,
    status: status,
    orderDate: DateTime(2026, 12, 10),
  );
}

void main() {
  group("OrderStock", () {
    test("stock leaves when confirmed and comes back when cancelled", () {
      expect(
        OrderStock.direction(OrderStatus.pending, OrderStatus.processing),
        -1,
      );
      expect(
        OrderStock.direction(OrderStatus.processing, OrderStatus.delivered),
        0,
      );
      expect(
        OrderStock.direction(OrderStatus.shipped, OrderStatus.cancelled),
        1,
      );
      expect(
        OrderStock.direction(OrderStatus.pending, OrderStatus.cancelled),
        0,
      );
    });

    test("takes from the product or from the variation, and counts sold", () {
      final order = _order();
      final shirt = OrderStock.apply(_shirt, order.items, -1);
      expect(shirt.stock, 3);
      expect(shirt.soldQuantity, 2);
      final shoe = OrderStock.apply(_shoe, order.items, -1);
      expect(shoe.variationFor("Black", "EU 42")!.stock, 1);
      expect(shoe.stock, 2, reason: "the total follows the variations");
      expect(shoe.soldQuantity, 1);
      final back = OrderStock.apply(shoe, order.items, 1);
      expect(back.stock, 3);
      expect(back.soldQuantity, 0);
    });

    test("refuses when the stock is not enough", () {
      expect(
        () => OrderStock.apply(_shoe, _order(shoes: 3).items, -1),
        throwsA(
          isA<AppException>().having(
            (e) => e.message,
            "message",
            contains("Black / EU 42"),
          ),
        ),
      );
    });
  });

  group("OrderPriceCheck (SEC-05)", () {
    test("a correct order has no issues", () {
      expect(OrderPriceCheck.check(_order(), [_shirt, _shoe]), isEmpty);
    });

    test("a changed price or a missing product is reported", () {
      final issues = OrderPriceCheck.check(_order(shoePrice: 1), [_shirt]);
      expect(issues.single.message, contains("not in the catalogue"));
      final cheap = OrderPriceCheck.check(_order(shoePrice: 1), [
        _shirt,
        _shoe,
      ]);
      expect(cheap.single.message, contains(r"store price is $120.00"));
    });
  });

  test("a discount must come from a real code and match it", () {
    const ten = CouponModel(code: "YAS10", type: CouponType.percent, value: 10);
    final base = _order();
    OrderModel withDiscount(double d, String code) => OrderModel(
      id: base.id,
      items: base.items,
      address: base.address,
      paymentMethod: base.paymentMethod,
      subtotal: base.subtotal,
      shippingFee: base.shippingFee,
      taxFee: base.taxFee,
      discount: d,
      couponCode: code,
      orderDate: base.orderDate,
    );
    final ok = withDiscount(base.subtotal * 0.1, "YAS10");
    expect(
      OrderPriceCheck.check(ok, [_shirt, _shoe], coupons: {"YAS10": ten}),
      isEmpty,
    );
    expect(
      OrderPriceCheck.check(
        withDiscount(50, "YAS10"),
        [_shirt, _shoe],
        coupons: {"YAS10": ten},
      ).single.message,
      contains("gives"),
    );
    expect(
      OrderPriceCheck.check(withDiscount(5, ""), [
        _shirt,
        _shoe,
      ]).single.message,
      contains("without a promo code"),
    );
    expect(
      OrderPriceCheck.check(withDiscount(5, "FAKE"), [
        _shirt,
        _shoe,
      ]).single.message,
      contains("does not exist"),
    );
  });

  test("shipping and tax are checked against the store settings", () {
    const egypt = StoreSettings(taxRate: 14, shippingFee: 5);
    final issues = OrderPriceCheck.check(_order(), [
      _shirt,
      _shoe,
    ], settings: egypt);
    expect(issues.single.message, contains("Tax"));
    expect(
      OrderPriceCheck.check(_order(), [
        _shirt,
        _shoe,
      ], settings: const StoreSettings()),
      isEmpty,
    );
  });

  group("OrdersCubit", () {
    late FakeAdminRepository admin;
    late OrdersCubit cubit;

    setUp(() async {
      admin = FakeAdminRepository(
        orders: [
          _order(id: "aaa111"),
          _order(id: "bbb222", status: OrderStatus.processing, userId: "c2"),
          _order(id: "ccc333", status: OrderStatus.cancelled),
        ],
        customers: [
          CustomerRecord(
            user: demoUser.copyWith(id: "c1", firstName: "Sara"),
          ),
          CustomerRecord(
            user: demoUser.copyWith(id: "c2", firstName: "Omar"),
          ),
        ],
      );
      cubit = OrdersCubit(
        adminRepository: admin,
        productRepository: fakeProducts([_shirt, _shoe]),
        couponRepository: fakeCoupons(),
        settingsRepository: FakeSettingsRepository(),
      );
      await cubit.load();
    });

    test("filters by status and searches customers", () {
      cubit.filterStatus(OrderStatus.processing);
      expect(cubit.state.visible.single.id, "bbb222");
      cubit.filterStatus(null);
      cubit.search("omar");
      expect(cubit.state.visible.single.id, "bbb222");
      cubit.search("#AAA");
      expect(cubit.state.visible.single.id, "aaa111");
      expect(cubit.countOf(OrderStatus.pending), 1);
    });

    test("a confirmed order is not deleted", () async {
      final processing = cubit.state.all.firstWhere((o) => o.id == "bbb222");
      expect(await cubit.delete([processing]), contains("Cancel it first"));
      final cancelled = cubit.state.all.firstWhere((o) => o.id == "ccc333");
      expect(await cubit.delete([cancelled]), isNull);
      expect(admin.orders.length, 2);
    });
  });

  group("OrderDetailsCubit", () {
    test("confirming takes stock; too little stock changes nothing", () async {
      final admin = FakeAdminRepository(orders: [_order()]);
      admin.products.addAll([_shirt, _shoe]);
      final cubit = OrderDetailsCubit(
        adminRepository: admin,
        order: admin.orders.single,
        products: const [_shirt, _shoe],
      );
      await cubit.changeStatus(OrderStatus.processing);
      expect(cubit.state.order.status, OrderStatus.processing);
      expect(cubit.state.saved, isTrue);
      expect(admin.products.first.stock, 3);

      final short = FakeAdminRepository(orders: [_order(shoes: 5)]);
      short.products.addAll([_shirt, _shoe]);
      final refused = OrderDetailsCubit(
        adminRepository: short,
        order: short.orders.single,
        products: const [_shirt, _shoe],
      );
      await refused.changeStatus(OrderStatus.processing);
      expect(refused.state.order.status, OrderStatus.pending);
      expect(refused.state.errorMessage, contains("Not enough stock"));
      expect(short.products.first.stock, 5);
    });
  });

  group("orders pages", () {
    testWidgets("filter, open an order, confirm it", (tester) async {
      final admin = FakeAdminRepository(
        orders: [
          _order(id: "aaa111"),
          _order(id: "bbb222", status: OrderStatus.delivered, shoePrice: 1),
        ],
        customers: [
          CustomerRecord(
            user: demoUser.copyWith(id: "c1", firstName: "Sara"),
          ),
        ],
      );
      admin.products.addAll([_shirt, _shoe]);
      await pumpAdmin(
        tester,
        deps: adminTestDependencies(
          auth: FakeAuthRepository(signedIn: true),
          admin: admin,
          products: fakeProducts([_shirt, _shoe]),
        ),
      );
      await tester.tap(find.text("Orders").first);
      await settle(tester);
      expect(find.text("All (2)"), findsOneWidget);
      expect(find.text("#AAA111"), findsOneWidget);

      await tester.tap(find.text("Delivered (1)"));
      await settle(tester);
      expect(find.text("#AAA111"), findsNothing);
      await tester.tap(find.text("All (2)"));
      await settle(tester);

      await tester.tap(find.byTooltip("View").first);
      await settle(tester);
      expect(find.text("Order #AAA111"), findsWidgets);
      expect(find.text("Prices match the store"), findsOneWidget);
      expect(find.text("Black / EU 42"), findsOneWidget);

      await tester.tap(find.byType(DropdownButtonFormField<OrderStatus>));
      await settle(tester);
      await tester.tap(find.text(OrderStatus.processing.label).last);
      await settle(tester);
      expect(find.text("Status changed to Processing"), findsOneWidget);
      expect(admin.orders.first.status, OrderStatus.processing);
      expect(admin.products.first.stock, 3);

      await tester.tap(find.text("Orders").last);
      await settle(tester);
      expect(find.text("Processing (1)"), findsOneWidget);
      await close(tester);
    });
  });
}
