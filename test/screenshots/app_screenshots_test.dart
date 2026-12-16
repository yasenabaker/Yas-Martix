import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/app.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';
import 'package:yas_martix/features/order/cubits/order_cubit/order_cubit.dart';
import 'package:yas_martix/features/personalization/cubits/address_cubit/address_cubit.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';
import 'package:yas_martix/features/wishlist/cubits/wishlist_cubit/wishlist_cubit.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_backend.dart';

/// Phone screenshots of the customer app, light and dark kept apart:
///   APP_SHOTS=1 flutter test test/screenshots --update-goldens
/// Output: `test/screenshots/out/NAME_light.png` and `NAME_dark.png`.
CatalogLoaded _catalog(BuildContext c) =>
    c.read<CatalogCubit>().state as CatalogLoaded;

void _fillCart(BuildContext c) {
  final cart = c.read<CartCubit>();
  for (final product in _catalog(
    c,
  ).products.where((p) => !p.isVariable).take(3)) {
    cart.addToCart(product, quantity: 1);
  }
}

void _fillWishlist(BuildContext c) {
  for (final product in _catalog(c).products.take(4)) {
    c.read<WishlistCubit>().toggleFavorite(product.id);
  }
}

void _placeOrders(BuildContext c) {
  for (var i = 0; i < 2; i++) {
    _fillCart(c);
    final cart = c.read<CartCubit>().state;
    final checkout = c.read<CheckoutCubit>().state;
    c.read<OrderCubit>().placeOrder(
      items: cart.items,
      address: c.read<AddressCubit>().state.selectedAddress!,
      paymentMethod: checkout.paymentMethod,
      summary: checkout.summary(cart.subtotal),
    );
  }
}

Future<void> Function(WidgetTester) _tab(String label) => (tester) async {
  await tester.tap(find.text(label).last);
};

final _shots = <ScreenCase>[
  const ScreenCase("01_onboarding", AppRoutes.onboardingScreens),
  const ScreenCase("02_login", AppRoutes.loginScreen),
  const ScreenCase("03_home", AppRoutes.navigationMenu),
  ScreenCase("04_store", AppRoutes.navigationMenu, afterOpen: _tab("Store")),
  ScreenCase(
    "05_product_details",
    AppRoutes.productDetails,
    arguments: (c) => _catalog(c).products.first,
  ),
  ScreenCase(
    "06_reviews",
    AppRoutes.productReviews,
    arguments: (c) => _catalog(c).products.first,
  ),
  ScreenCase("07_cart", AppRoutes.cart, prepare: _fillCart),
  ScreenCase("08_checkout", AppRoutes.checkout, prepare: _fillCart),
  ScreenCase("09_orders", AppRoutes.order, prepare: _placeOrders),
  ScreenCase(
    "10_wishlist",
    AppRoutes.navigationMenu,
    prepare: _fillWishlist,
    afterOpen: _tab("Wishlist"),
  ),
  ScreenCase(
    "11_profile",
    AppRoutes.navigationMenu,
    afterOpen: _tab("Profile"),
  ),
  ScreenCase("12_help", AppRoutes.storePage, arguments: (_) => "help"),
];

Future<void> _loadIconFonts() async {
  final home = Platform.environment["HOME"]!;
  final iconsax = FontLoader("packages/iconsax/iconsax")
    ..addFont(
      File(
        "$home/.pub-cache/hosted/pub.dev/iconsax-0.0.8/lib/assets/fonts/iconsax.ttf",
      ).readAsBytes().then((b) => ByteData.view(b.buffer)),
    );
  await iconsax.load();
  final sdk = Platform.environment["FLUTTER_ROOT"]!;
  final material = FontLoader("MaterialIcons")
    ..addFont(
      File(
        "$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf",
      ).readAsBytes().then((b) => ByteData.view(b.buffer)),
    );
  await material.load();
}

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

void main() {
  final enabled = Platform.environment.containsKey("APP_SHOTS");
  setUpAll(() async {
    if (enabled) await _loadIconFonts();
  });

  for (final shot in _shots) {
    for (final brightness in Brightness.values) {
      testWidgets("${shot.name}_${brightness.name}", skip: !enabled, (
        tester,
      ) async {
        tester.view.physicalSize = const Size(412 * 3, 892 * 3);
        tester.view.devicePixelRatio = 3;
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(() => resetView(tester));
        await pumpApp(
          tester,
          dependencies:
              shot.route == AppRoutes.onboardingScreens ||
                  shot.route == AppRoutes.loginScreen
              ? testDependencies(signedIn: false)
              : null,
          initialRoute:
              shot.route == AppRoutes.onboardingScreens ||
                  shot.route == AppRoutes.loginScreen
              ? shot.route
              : AppRoutes.navigationMenu,
        );
        final context = tester.element(find.byType(Navigator).first);
        shot.prepare?.call(context);
        await settle(tester);
        if (shot.route != AppRoutes.navigationMenu &&
            shot.route != AppRoutes.onboardingScreens &&
            shot.route != AppRoutes.loginScreen) {
          Navigator.of(
            context,
          ).pushNamed(shot.route, arguments: shot.arguments?.call(context));
        }
        await settle(tester);
        await shot.afterOpen?.call(tester);
        await settle(tester);
        await _waitForPictures(tester);
        await expectLater(
          find.byType(App),
          matchesGoldenFile("out/${shot.name}_${brightness.name}.png"),
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      });
    }
  }
}
