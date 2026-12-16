import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/admin/admin_app.dart';
import 'package:yas_martix/admin/admin_dependencies.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/banner_model.dart';
import 'package:yas_martix/core/data/models/coupon_model.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/models/product_variation_model.dart';
import 'package:yas_martix/core/data/models/order_item_model.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_backend.dart';
import '../helpers/ui_checks.dart';
import '../widgets/widget_test_helpers.dart';

/// Orders across this month and last month in every status.
List<OrderModel> sampleOrders() {
  final now = DateTime.now();
  var n = 0;
  OrderModel order(int daysAgo, double subtotal, OrderStatus status) =>
      OrderModel(
        id: "order${n++}xyz",
        userId: "c${n % 3}",
        items: [
          OrderItemModel(
            productId: "p$n",
            title: "Product $n",
            image: "assets/images/products/NikeAirMax.png",
            brandId: "b",
            quantity: 1 + n % 3,
            // The line adds up to the order's subtotal.
            unitPrice: subtotal / (1 + n % 3),
          ),
        ],
        address: demoAddresses.first,
        paymentMethod: PaymentMethod.visa,
        subtotal: subtotal,
        shippingFee: 10,
        taxFee: 5,
        status: status,
        orderDate: now.subtract(Duration(days: daysAgo)),
      );
  return [
    for (var i = 0; i < 24; i++)
      order(i * 2, 50.0 + i * 37, OrderStatus.values[i % 5]),
  ];
}

FakeAdminRepository adminWithData() => FakeAdminRepository(
  orders: sampleOrders(),
  productCount: 15,
  customers: [
    for (var i = 0; i < 5; i++)
      CustomerRecord(
        user: demoUser.copyWith(id: "c$i"),
        registeredAt: DateTime.now().subtract(Duration(days: i * 9)),
      ),
  ],
);

Future<void> pumpAdmin(
  WidgetTester tester, {
  required AdminDependencies deps,
  Size size = const Size(1440, 900),
  ThemeMode themeMode = ThemeMode.light,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(() => resetView(tester));
  await tester.pumpWidget(
    AdminApp(key: UniqueKey(), dependencies: deps, themeMode: themeMode),
  );
  await settle(tester);
}

/// A sample product turned into a variable one (each colour and size).
ProductModel variableSample(ProductModel product) => product.copyWith(
  variations: [
    for (final color in product.colors)
      for (final size in product.sizes)
        ProductVariationModel(
          color: color,
          size: size,
          stock: (color.length + size.length) % 5,
          price: size.endsWith("44") ? product.price + 10 : 0,
        ),
  ],
);

Future<void> close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

Future<void> signIn(WidgetTester tester) async {
  await tester.enterText(
    find.widgetWithText(TextFormField, "E-Mail"),
    demoEmail,
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, "Password"),
    demoPassword,
  );
  await tester.tap(find.text("Sign In"));
  await settle(tester);
}

void main() {
  group("admin flows", () {
    testWidgets("an admin signs in and lands on the dashboard", (tester) async {
      await pumpAdmin(
        tester,
        deps: adminTestDependencies(admin: adminWithData()),
      );
      expect(find.text("Welcome Back"), findsOneWidget);

      await signIn(tester);

      expect(find.text("Dashboard"), findsWidgets);
      expect(find.text("Sales total"), findsOneWidget);
      expect(find.text("Recent Orders"), findsOneWidget);
      expect(find.textContaining("NaN"), findsNothing);
      await close(tester);
    });

    testWidgets("a customer account stays on the login page", (tester) async {
      final auth = FakeAuthRepository();
      await pumpAdmin(
        tester,
        deps: adminTestDependencies(
          auth: auth,
          admin: FakeAdminRepository(admins: {}),
        ),
      );
      await signIn(tester);

      expect(
        find.text("This account does not have admin access."),
        findsOneWidget,
      );
      expect(find.text("Sales total"), findsNothing);
      expect(auth.currentUser, isNull);
      await close(tester);
    });

    testWidgets("an empty store loads demo data, then removes it", (
      tester,
    ) async {
      final admin = FakeAdminRepository();
      await pumpAdmin(
        tester,
        deps: adminTestDependencies(
          auth: FakeAuthRepository(signedIn: true),
          admin: admin,
        ),
      );
      expect(find.text("Your store has no products yet"), findsOneWidget);

      await tester.tap(find.text("Load demo data"));
      await settle(tester);

      expect(admin.productCount, greaterThan(0), reason: "catalogue imported");
      expect(admin.customers.length, 12);
      expect(admin.orders.length, 36);
      expect(find.text("Demo data loaded"), findsOneWidget);
      expect(find.text("Demo data is loaded (12 customers)"), findsOneWidget);

      await tester.ensureVisible(find.text("Remove demo data"));
      await tester.pump();
      await tester.tap(find.text("Remove demo data"));
      await settle(tester);
      expect(admin.customers, isEmpty);
      expect(admin.orders, isEmpty);
      await close(tester);
    });

    testWidgets("sidebar opens a section; logout returns to login", (
      tester,
    ) async {
      await pumpAdmin(
        tester,
        deps: adminTestDependencies(
          auth: FakeAuthRepository(signedIn: true),
          admin: adminWithData(),
        ),
      );
      await tester.tap(find.text("Settings"));
      await settle(tester);
      expect(find.text("Dashboard  /  "), findsNothing);
      expect(find.text("Store Settings"), findsOneWidget);

      await tester.tap(find.text("Logout"));
      await settle(tester);
      expect(find.text("Welcome Back"), findsOneWidget);
      await close(tester);
    });

    testWidgets("page search opens the matching page", (tester) async {
      await pumpAdmin(
        tester,
        deps: adminTestDependencies(
          auth: FakeAuthRepository(signedIn: true),
          admin: adminWithData(),
        ),
      );
      await tester.enterText(
        find.widgetWithText(TextField, "Search anything..."),
        "cust",
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      expect(find.text("Search name, email or phone"), findsOneWidget);
      expect(find.text("Customers"), findsWidgets);
      await close(tester);
    });

    testWidgets("below desktop the menu is a drawer", (tester) async {
      await pumpAdmin(
        tester,
        size: const Size(390, 844),
        deps: adminTestDependencies(
          auth: FakeAuthRepository(signedIn: true),
          admin: adminWithData(),
        ),
      );
      expect(find.text("Brands"), findsNothing);
      await tester.tap(find.byTooltip("Menu"));
      await settle(tester);
      await tester.tap(find.text("Brands"));
      await settle(tester);
      expect(find.text("Create New Brand"), findsOneWidget);
      await close(tester);
    });
  });

  group("every admin page fits every screen", () {
    const sizes = {
      "android phone": Size(360, 690),
      "iphone": Size(390, 844),
      "tablet": Size(768, 1024),
      "tablet landscape": Size(1024, 768),
      "laptop": Size(1366, 768),
      "desktop": Size(1440, 900),
    };
    final pages =
        <String, (bool signedIn, FakeAdminRepository Function(), String?)>{
          "login": (false, FakeAdminRepository.new, null),
          "dashboard, empty store": (true, FakeAdminRepository.new, null),
          "dashboard with orders": (true, adminWithData, null),
          "profile": (true, adminWithData, AdminRoutes.profile),
          "settings": (true, adminWithData, AdminRoutes.settings),
          "store pages": (true, adminWithData, AdminRoutes.pages),
          "edit store page": (true, adminWithData, AdminRoutes.editPage),
          "media": (true, adminWithData, AdminRoutes.media),
          "coupons": (true, adminWithData, AdminRoutes.coupons),
          "create coupon": (true, adminWithData, AdminRoutes.createCoupon),
          "customers": (true, adminWithData, AdminRoutes.customers),
          "banners": (true, adminWithData, AdminRoutes.banners),
          "create banner": (true, adminWithData, AdminRoutes.createBanner),
          "customer details": (
            true,
            adminWithData,
            AdminRoutes.customerDetails,
          ),
          "categories": (true, adminWithData, AdminRoutes.categories),
          "create category": (true, adminWithData, AdminRoutes.createCategory),
          "brands": (true, adminWithData, AdminRoutes.brands),
          "create brand": (true, adminWithData, AdminRoutes.createBrand),
          "products": (true, adminWithData, AdminRoutes.products),
          "create product": (true, adminWithData, AdminRoutes.createProduct),
          "orders": (true, adminWithData, AdminRoutes.orders),
          "order details": (true, adminWithData, AdminRoutes.orderDetails),
          "edit variable product": (
            true,
            adminWithData,
            AdminRoutes.editProduct,
          ),
        };

    for (final page in pages.entries) {
      for (final size in sizes.entries) {
        for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
          for (final textScale in [1.0, 1.3]) {
            final name =
                "${page.key} | ${size.key} | ${themeMode.name} | x$textScale";
            testWidgets(name, (tester) async {
              final errors = <String>[];
              final previous = FlutterError.onError;
              FlutterError.onError = (details) {
                final first = details.exceptionAsString().split("\n").first;
                final source = RegExp(
                  r"lib/(\S+\.dart):(\d+)",
                ).firstMatch(details.toString());
                errors.add(
                  "$first${source == null ? "" : " [${source.group(1)}:${source.group(2)}]"}",
                );
              };
              tester.platformDispatcher.textScaleFactorTestValue = textScale;
              try {
                final (signedIn, admin, route) = page.value;
                await pumpAdmin(
                  tester,
                  size: size.value,
                  themeMode: themeMode,
                  deps: adminTestDependencies(
                    auth: FakeAuthRepository(signedIn: signedIn),
                    admin: admin(),
                    categories: fakeCategories(
                      (await FakeShopRepository().fetchCatalog()).categories,
                    ),
                    brands: fakeBrands(
                      (await FakeShopRepository().fetchCatalog()).brands,
                    ),
                    products: fakeProducts(
                      (await FakeShopRepository().fetchCatalog()).products,
                    ),
                  ),
                );
                if (route != null) {
                  final navigator = tester.state<NavigatorState>(
                    find.byType(Navigator).first,
                  );
                  final sample = await FakeShopRepository().fetchCatalog();
                  navigator.pushReplacementNamed(
                    route,
                    arguments: route == AdminRoutes.editPage
                        ? "shipping"
                        : route == AdminRoutes.createCoupon
                        ? (item: null, existing: const <CouponModel>[])
                        : route == AdminRoutes.createBanner
                        ? (item: null, targets: BannerTargets.fixed)
                        : route == AdminRoutes.customerDetails
                        ? (
                            customer: adminWithData().customers.first,
                            orders: sampleOrders().take(6).toList(),
                          )
                        : route == AdminRoutes.orderDetails
                        ? (
                            order: sampleOrders().first,
                            customer: null,
                            products: sample.products,
                            coupons: const <String, CouponModel>{},
                            settings: null,
                          )
                        : route.startsWith(AdminRoutes.products)
                        ? (
                            item: route == AdminRoutes.editProduct
                                ? variableSample(sample.products.first)
                                : null,
                            brands: sample.brands,
                            categories: sample.categories,
                          )
                        : route.startsWith(AdminRoutes.brands)
                        ? (
                            item: null,
                            existing: const <BrandModel>[],
                            categories: sample.categories,
                          )
                        : (item: null, existing: const <CategoryModel>[]),
                  );
                  await settle(tester);
                }
                errors.addAll(uiProblems(tester));
                // Scroll to the bottom so every section is laid out.
                final scrollables = find.byType(Scrollable);
                if (scrollables.evaluate().isNotEmpty) {
                  await tester.drag(scrollables.first, const Offset(0, -3000));
                  await settle(tester);
                  errors.addAll(uiProblems(tester));
                }
              } finally {
                await close(tester);
                FlutterError.onError = previous;
              }
              expect(errors, isEmpty, reason: errors.join("\n"));
            });
          }
        }
      }
    }
  });
}
