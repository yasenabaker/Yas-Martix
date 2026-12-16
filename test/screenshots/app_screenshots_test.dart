import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lottie/lottie.dart';
import 'package:yas_martix/core/common/widgets/success_screen/success_screen.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/features/all_products/presentation/screens/all_products_screen.dart';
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
import '../helpers/privacy_rects.dart';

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
  const ScreenCase("01_onboarding_1", AppRoutes.onboardingScreens),
  ScreenCase(
    "02_onboarding_2",
    AppRoutes.onboardingScreens,
    afterOpen: _nextOnboarding(1),
  ),
  ScreenCase(
    "03_onboarding_3",
    AppRoutes.onboardingScreens,
    afterOpen: _nextOnboarding(2),
  ),
  const ScreenCase("04_login", AppRoutes.loginScreen),
  const ScreenCase("05_sign_up", AppRoutes.signUpScreen),
  const ScreenCase("06_verify_email", AppRoutes.verifyEmailScreen),
  const ScreenCase("07_account_created", AppRoutes.successScreen),
  const ScreenCase("08_forgot_password", AppRoutes.forgetPassword),
  const ScreenCase("09_home", AppRoutes.navigationMenu),
  ScreenCase("10_store", AppRoutes.navigationMenu, afterOpen: _tab("Store")),
  ScreenCase(
    "11_category",
    AppRoutes.subCategories,
    arguments: (c) => _catalog(c).categories.first,
  ),
  ScreenCase(
    "12_brand_products",
    AppRoutes.brandProducts,
    arguments: (c) => _catalog(c).brands.first,
  ),
  ScreenCase(
    "13_all_products",
    AppRoutes.allProducts,
    arguments: (c) => AllProductsArgs(
      title: "Popular Products",
      products: _catalog(c).products,
    ),
  ),
  const ScreenCase("14_search", AppRoutes.search),
  ScreenCase(
    "15_product_details",
    AppRoutes.productDetails,
    arguments: (c) => _catalog(c).products.first,
  ),
  ScreenCase(
    "16_reviews",
    AppRoutes.productReviews,
    arguments: (c) => _catalog(c).products.first,
  ),
  ScreenCase(
    "17_write_review",
    AppRoutes.writeReview,
    arguments: (c) => _catalog(c).products.first,
  ),
  ScreenCase(
    "18_wishlist",
    AppRoutes.navigationMenu,
    prepare: _fillWishlist,
    afterOpen: _tab("Wishlist"),
  ),
  ScreenCase("19_cart", AppRoutes.cart, prepare: _fillCart),
  ScreenCase("20_checkout", AppRoutes.checkout, prepare: _fillCart),
  ScreenCase(
    "21_choose_payment",
    AppRoutes.checkout,
    prepare: _fillCart,
    afterOpen: (tester) async {
      await tester.tap(find.text("Change").first);
    },
  ),
  ScreenCase(
    "22_order_placed",
    AppRoutes.successScreen,
    arguments: (_) => SuccessScreenArgs(
      image: YImageStrings.successfulPaymentIcon,
      title: "Order placed!",
      subTitle:
          "Your order #ORDER1 is confirmed and will arrive in about 3 days.",
      buttonText: "Continue Shopping",
      onPressed: (context) => Navigator.of(context).pop(),
    ),
  ),
  ScreenCase("23_orders", AppRoutes.order, prepare: _placeOrders),
  ScreenCase(
    "24_profile",
    AppRoutes.navigationMenu,
    afterOpen: _tab("Profile"),
  ),
  const ScreenCase("25_edit_profile", AppRoutes.userProfile),
  const ScreenCase("26_addresses", AppRoutes.address),
  const ScreenCase("27_add_address", AppRoutes.addNewAddress),
  const ScreenCase("28_payment_methods", AppRoutes.paymentMethods),
  const ScreenCase("29_my_coupons", AppRoutes.myCoupons),
  const ScreenCase("30_notifications", AppRoutes.notifications),
  const ScreenCase("31_account_privacy", AppRoutes.accountPrivacy),
  ScreenCase("32_help", AppRoutes.storePage, arguments: (_) => "help"),
  ScreenCase(
    "33_privacy_policy",
    AppRoutes.storePage,
    arguments: (_) => "privacy",
  ),
  ScreenCase("34_terms", AppRoutes.storePage, arguments: (_) => "terms"),
];

/// Swipes the onboarding [pages] times.
Future<void> Function(WidgetTester) _nextOnboarding(int pages) =>
    (tester) async {
      for (var i = 0; i < pages; i++) {
        await tester.tap(find.byIcon(Iconsax.arrow_right_3));
        await settle(tester);
      }
    };

/// Lottie reads its file for real, outside the test clock; then it plays
/// a little so the picture is mid-animation, not the empty first frame.
Future<void> _waitForLottie(WidgetTester tester) async {
  if (find.byType(Lottie).evaluate().isEmpty) return;
  // Some files carry their own pictures, decoded by the real engine.
  for (var round = 0; round < 30; round++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 400)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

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
  final cupertino = FontLoader("packages/cupertino_icons/CupertinoIcons")
    ..addFont(
      File(
        "$home/.pub-cache/hosted/pub.dev/cupertino_icons-1.0.8/assets/CupertinoIcons.ttf",
      ).readAsBytes().then((b) => ByteData.view(b.buffer)),
    );
  await cupertino.load();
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
        // Real soft shadows, not the solid outlines tests draw by default.
        debugDisableShadows = false;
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
        await _waitForLottie(tester);
        await _waitForPictures(tester);
        await writePrivacyRects(
          tester,
          "test/screenshots/out/${shot.name}_${brightness.name}.png",
        );
        await expectLater(
          find.byType(App),
          matchesGoldenFile("out/${shot.name}_${brightness.name}.png"),
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
        debugDisableShadows = true;
      });
    }
  }
}
