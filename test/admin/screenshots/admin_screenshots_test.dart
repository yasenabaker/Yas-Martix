// Renders the admin panel to PNG files for review (not part of the
// normal test run):
//   ADMIN_SHOTS=1 flutter test test/admin/screenshots --update-goldens
@Tags(["screenshots"])
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/admin/admin_app.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/core/data/models/banner_model.dart';
import 'package:yas_martix/core/data/models/coupon_model.dart';
import 'package:yas_martix/core/data/demo/demo_data.dart';
import 'package:yas_martix/core/data/models/media_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/admin/features/media/cubit/media_cubit.dart';
import 'package:yas_martix/admin/features/media/presentation/widgets/media_grid.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

import '../../helpers/privacy_rects.dart';
import '../../helpers/app_test_harness.dart';
import '../../helpers/fake_backend.dart';
import '../admin_screens_test.dart' show variableSample;
import '../../widgets/widget_test_helpers.dart';

Future<void> _loadIconFonts() async {
  final home = Platform.environment["HOME"]!;
  final iconsax = FontLoader("packages/iconsax/iconsax")
    ..addFont(
      File(
        "$home/.pub-cache/hosted/pub.dev/iconsax-0.0.8/lib/assets/fonts/iconsax.ttf",
      ).readAsBytes().then((b) => ByteData.view(b.buffer)),
    );
  await iconsax.load();
  // Flutter's own icons (pagination arrows, chip ticks) from the SDK.
  final sdk = Platform.environment["FLUTTER_ROOT"]!;
  final material = FontLoader("MaterialIcons")
    ..addFont(
      File(
        "$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf",
      ).readAsBytes().then((b) => ByteData.view(b.buffer)),
    );
  await material.load();
}

/// Pictures load in the background and fade in (AppPicture); wait for
/// them, so a screenshot shows the real page.
Future<void> _waitForPictures(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      final image = element.widget as Image;
      await precacheImage(image.image, element, onError: (_, _) {});
    }
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// The same customers, addresses and orders "Load demo data" adds,
/// so the pictures show a busy store with a different face per customer.
late DemoData _demo;

FakeAdminRepository _showcaseAdmin() => FakeAdminRepository(
  orders: _demo.orders,
  productCount: _demo.products.length,
  customers: [
    for (final c in _demo.customers)
      CustomerRecord(user: c.user, registeredAt: c.registeredAt),
  ],
);

FakeAddressRepository _showcaseAddresses() {
  final repo = FakeAddressRepository(withDemoAddresses: false);
  for (final c in _demo.customers) {
    repo.byUser[c.user.id] = [...c.addresses];
    if (c.addresses.isNotEmpty) repo.selected[c.user.id] = c.addresses.first.id;
  }
  return repo;
}

/// The demo customer with the most orders, and those orders.
(CustomerRecord, List<OrderModel>) _bestCustomer() {
  final c =
      (_demo.customers.toList()..sort(
            (a, b) => _demo.orders
                .where((o) => o.userId == b.user.id)
                .length
                .compareTo(
                  _demo.orders.where((o) => o.userId == a.user.id).length,
                ),
          ))
          .first;
  return (
    CustomerRecord(user: c.user, registeredAt: c.registeredAt),
    _demo.orders.where((o) => o.userId == c.user.id).toList(),
  );
}

void main() {
  final enabled = Platform.environment.containsKey("ADMIN_SHOTS");

  setUpAll(() async {
    if (enabled) await _loadIconFonts();
    final catalog = await FakeShopRepository().fetchCatalog();
    _demo = DemoData.build(catalog, now: DateTime.now());
  });

  const cases = {
    "desktop": Size(1440, 900),
    "tablet": Size(1024, 768),
    "mobile": Size(390, 844),
  };

  for (final entry in cases.entries) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets("dashboard ${entry.key} ${mode.name}", skip: !enabled, (
        tester,
      ) async {
        debugDisableShadows = false; // real soft shadows
        tester.view.physicalSize = entry.value * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(() => resetView(tester));
        await tester.pumpWidget(
          AdminApp(
            dependencies: adminTestDependencies(
              auth: FakeAuthRepository(signedIn: true),
              admin: _showcaseAdmin(),
              addresses: _showcaseAddresses(),
            ),
            themeMode: mode,
          ),
        );
        await settle(tester);
        await _waitForPictures(tester);
        await writePrivacyRects(
          tester,
          "test/admin/screenshots/out/dashboard_${entry.key}_${mode.name}.png",
        );
        await expectLater(
          find.byType(AdminApp),
          matchesGoldenFile("out/dashboard_${entry.key}_${mode.name}.png"),
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
        debugDisableShadows = true;
      });
    }
  }

  testWidgets("login desktop light", skip: !enabled, (tester) async {
    debugDisableShadows = false; // real soft shadows
    tester.view.physicalSize = const Size(1440, 900) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(() => resetView(tester));
    await tester.pumpWidget(AdminApp(dependencies: adminTestDependencies()));
    await settle(tester);
    await _waitForPictures(tester);
    await writePrivacyRects(
      tester,
      "test/admin/screenshots/out/login_desktop_light.png",
    );
    await expectLater(
      find.byType(AdminApp),
      matchesGoldenFile("out/login_desktop_light.png"),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    debugDisableShadows = true;
  });

  // The customer app's login, to check the logo there too.
  for (final mode in [Brightness.light, Brightness.dark]) {
    testWidgets("app login phone ${mode.name}", skip: !enabled, (tester) async {
      debugDisableShadows = false; // real soft shadows
      tester.view.physicalSize = const Size(390, 844) * 3;
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.platformBrightnessTestValue = mode;
      addTearDown(() => resetView(tester));
      await pumpApp(
        tester,
        initialRoute: AppRoutes.loginScreen,
        dependencies: testDependencies(signedIn: false),
      );
      await writePrivacyRects(
        tester,
        "test/admin/screenshots/out/app_login_${mode.name}.png",
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile("out/app_login_${mode.name}.png"),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
      debugDisableShadows = true;
    });
  }

  // Categories: the table and the create form.
  for (final page in [
    AdminRoutes.categories,
    AdminRoutes.createCategory,
    AdminRoutes.brands,
    AdminRoutes.createBrand,
    AdminRoutes.products,
    AdminRoutes.createProduct,
    AdminRoutes.editProduct,
    AdminRoutes.orders,
    AdminRoutes.orderDetails,
    AdminRoutes.customers,
    AdminRoutes.customerDetails,
    AdminRoutes.banners,
    AdminRoutes.createBanner,
    AdminRoutes.coupons,
    AdminRoutes.createCoupon,
    AdminRoutes.media,
    AdminRoutes.profile,
    AdminRoutes.settings,
    AdminRoutes.pages,
    AdminRoutes.editPage,
  ]) {
    for (final size in {
      "desktop": const Size(1440, 900),
      "mobile": const Size(390, 844),
      // The whole product form, variations included.
      if (page == AdminRoutes.editProduct) "full": const Size(1440, 2400),
    }.entries) {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        final name =
            "${page.split("/").where((p) => p.isNotEmpty).join("_")}_${size.key}_${mode.name}";
        testWidgets(name, skip: !enabled, (tester) async {
          debugDisableShadows = false; // real soft shadows
          tester.view.physicalSize = size.value * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(() => resetView(tester));
          final sample = await FakeShopRepository().fetchCatalog();
          final categories = sample.categories;
          await tester.pumpWidget(
            AdminApp(
              dependencies: adminTestDependencies(
                auth: FakeAuthRepository(signedIn: true),
                admin: _showcaseAdmin(),
                addresses: _showcaseAddresses(),
                media: FakeMediaRepository(
                  canUpload: true,
                  // The same pictures "Load demo data" adds.
                  items: DemoData.demoMedia(),
                ),
                coupons: fakeCoupons([
                  const CouponModel(
                    code: "YAS10",
                    type: CouponType.percent,
                    value: 10,
                  ),
                  CouponModel(
                    code: "EID50",
                    type: CouponType.fixed,
                    value: 50,
                    minimumOrder: 300,
                    expiresAt: DateTime(2027, 4, 1),
                  ),
                  CouponModel(
                    code: "SUMMER25",
                    type: CouponType.percent,
                    value: 25,
                    expiresAt: DateTime(2026, 9, 1),
                  ),
                  const CouponModel(
                    code: "VIP15",
                    type: CouponType.percent,
                    value: 15,
                    active: false,
                  ),
                ]),
                banners: fakeBanners([
                  for (final (i, image) in const [
                    "assets/images/banners/banner_2.jpg",
                    "assets/images/banners/banner_3.jpg",
                    "assets/images/banners/promo-banner-1.png",
                  ].indexed)
                    BannerModel(
                      id: "b$i",
                      image: image,
                      target: const ["all-products", "brand:nike", ""][i],
                      active: i != 2,
                      createdAt: DateTime(2026, 12, 1 + i, 10, 30),
                    ),
                ]),
                categories: fakeCategories([
                  for (var i = 0; i < categories.length; i++)
                    categories[i].copyWith(
                      createdAt: DateTime(2026, 12, 1 + i, 10, 30),
                      parentId: i == 3 ? categories[0].id : "",
                    ),
                ]),
                brands: fakeBrands([
                  for (var i = 0; i < sample.brands.length; i++)
                    sample.brands[i].copyWith(
                      createdAt: DateTime(2026, 12, 1 + i, 10, 30),
                      categoryIds: <String>{
                        for (final p in sample.products)
                          if (p.brandId == sample.brands[i].id)
                            ...p.categoryIds,
                      }.toList(),
                    ),
                ]),
                products: fakeProducts([
                  for (var i = 0; i < sample.products.length; i++)
                    (i == 0
                            ? variableSample(sample.products[i])
                            : sample.products[i])
                        .copyWith(
                          createdAt: DateTime(2026, 12, 1 + i % 28, 10, 30),
                          soldQuantity: (i * 7) % 23,
                          isPublished: i != 2,
                        ),
                ]),
              ),
              themeMode: mode,
            ),
          );
          await settle(tester);
          // For the "loading" shot nothing may be cached yet.
          if (page == AdminRoutes.products) {
            imageCache
              ..clear()
              ..clearLiveImages();
          }
          tester
              .state<NavigatorState>(find.byType(Navigator).first)
              .pushReplacementNamed(
                page,
                arguments: page == AdminRoutes.editPage
                    ? "shipping"
                    : page == AdminRoutes.createCoupon
                    ? (item: null, existing: const <CouponModel>[])
                    : page == AdminRoutes.createBanner
                    ? (item: null, targets: BannerTargets.fixed)
                    : page == AdminRoutes.customerDetails
                    ? (customer: _bestCustomer().$1, orders: _bestCustomer().$2)
                    : page == AdminRoutes.orderDetails
                    ? (
                        order: _bestCustomer().$2.firstWhere(
                          (OrderModel o) => o.items.length > 1,
                          orElse: () => _bestCustomer().$2.first,
                        ),
                        customer: _bestCustomer().$1,
                        products: sample.products,
                        coupons: const <String, CouponModel>{},
                        settings: null,
                      )
                    : page.startsWith(AdminRoutes.products)
                    ? (
                        item: page == AdminRoutes.editProduct
                            ? variableSample(sample.products.first)
                            : null,
                        brands: sample.brands,
                        categories: categories,
                      )
                    : page.startsWith(AdminRoutes.brands)
                    ? (
                        item: null,
                        existing: sample.brands,
                        categories: categories,
                      )
                    : (item: null, existing: categories),
              );
          // The products page while its pictures are still loading: only
          // frames, no real waiting, so the files are not read yet and the
          // course's shimmer fills each picture's place.
          if (page == AdminRoutes.products) {
            for (var i = 0; i < 8; i++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
            await writePrivacyRects(
              tester,
              "test/admin/screenshots/out/${name}_loading.png",
            );
            await expectLater(
              find.byType(AdminApp),
              matchesGoldenFile("out/${name}_loading.png"),
            );
          }
          await settle(tester);
          if (page == AdminRoutes.media) {
            await tester.tap(find.text("Upload Images"));
            await tester
                .element(find.byType(MediaGrid))
                .read<MediaCubit>()
                .showFolder(MediaFolder.products);
            await settle(tester);
          }
          await _waitForPictures(tester);
          await writePrivacyRects(
            tester,
            "test/admin/screenshots/out/$name.png",
          );
          await expectLater(
            find.byType(AdminApp),
            matchesGoldenFile("out/$name.png"),
          );
          // The picture dialog and the picker sheet (course videos 95-96).
          if (page == AdminRoutes.media) {
            final tile = find.bySemanticsLabel("NikeAirMax.png").first;
            await tester.ensureVisible(tile);
            await tester.pumpAndSettle();
            await tester.tap(tile);
            await settle(tester);
            await _waitForPictures(tester);
            await writePrivacyRects(
              tester,
              "test/admin/screenshots/out/${name}_details.png",
            );
            await expectLater(
              find.byType(AdminApp),
              matchesGoldenFile("out/${name}_details.png"),
            );
          }
          if (page == AdminRoutes.createBanner) {
            await tester.tap(
              find.bySemanticsLabel(RegExp("^Choose banner image")),
            );
            await settle(tester);
            await _waitForPictures(tester);
            await writePrivacyRects(
              tester,
              "test/admin/screenshots/out/${name}_picker.png",
            );
            await expectLater(
              find.byType(AdminApp),
              matchesGoldenFile("out/${name}_picker.png"),
            );
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 5));
          debugDisableShadows = true;
        });
      }
    }
  }
}
