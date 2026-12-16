import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/all_products/presentation/screens/all_products_screen.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';
import 'package:yas_martix/features/order/cubits/order_cubit/order_cubit.dart';
import 'package:yas_martix/features/personalization/cubits/address_cubit/address_cubit.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';
import 'package:yas_martix/features/wishlist/cubits/wishlist_cubit/wishlist_cubit.dart';

import '../helpers/app_test_harness.dart';

/// Every screen of the app, opened the way a user reaches it.
/// When a route is added to app_router.dart, add it here too.
CatalogLoaded _catalog(BuildContext c) =>
    c.read<CatalogCubit>().state as CatalogLoaded;

/// The product with the longest name stresses the layouts the most.
Object _longestProduct(BuildContext c) =>
    (_catalog(c).products.toList()
          ..sort((a, b) => b.title.length.compareTo(a.title.length)))
        .first;

void _fillCart(BuildContext c) {
  final cart = c.read<CartCubit>();
  for (final product in _catalog(c).products.take(4)) {
    cart.addToCart(product, quantity: 2);
  }
}

/// Customers ordering 10+ pieces: two-digit quantities and big totals.
void _fillCartLarge(BuildContext c) {
  final cart = c.read<CartCubit>();
  final products = _catalog(c).products.toList()
    ..sort((a, b) => b.price.compareTo(a.price));
  for (final product in products.take(3)) {
    cart.addToCart(product, quantity: product.stock);
  }
}

void _fillWishlist(BuildContext c) {
  for (final product in _catalog(c).products.take(4)) {
    c.read<WishlistCubit>().toggleFavorite(product.id);
  }
}

void _placeOrder(BuildContext c) {
  // Saved by the in-memory order repository; settle() lets it finish.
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

Future<void> Function(WidgetTester) _tab(String label) => (tester) async {
  await tester.tap(find.text(label).last);
};

final screens = <ScreenCase>[
  const ScreenCase("onboarding", AppRoutes.onboardingScreens),
  const ScreenCase("login", AppRoutes.loginScreen),
  const ScreenCase("sign up", AppRoutes.signUpScreen),
  const ScreenCase("verify email", AppRoutes.verifyEmailScreen),
  const ScreenCase("success", AppRoutes.successScreen),
  const ScreenCase("forgot password", AppRoutes.forgetPassword),
  ScreenCase(
    "reset password",
    AppRoutes.resetPassword,
    arguments: (_) => "a.very.long.email.address@yasmartix.com",
  ),
  const ScreenCase("home", AppRoutes.navigationMenu),
  ScreenCase("store", AppRoutes.navigationMenu, afterOpen: _tab("Store")),
  ScreenCase(
    "wishlist",
    AppRoutes.navigationMenu,
    prepare: _fillWishlist,
    afterOpen: _tab("Wishlist"),
  ),
  const ScreenCase(
    "empty wishlist",
    AppRoutes.navigationMenu,
  ).copyWithTab("Wishlist"),
  ScreenCase("profile", AppRoutes.navigationMenu, afterOpen: _tab("Profile")),
  ScreenCase(
    "product details",
    AppRoutes.productDetails,
    arguments: _longestProduct,
  ),
  ScreenCase("reviews", AppRoutes.productReviews, arguments: _longestProduct),
  ScreenCase("write review", AppRoutes.writeReview, arguments: _longestProduct),
  ScreenCase("cart", AppRoutes.cart, prepare: _fillCart),
  const ScreenCase("empty cart", AppRoutes.cart),
  ScreenCase("cart, large quantities", AppRoutes.cart, prepare: _fillCartLarge),
  ScreenCase("checkout", AppRoutes.checkout, prepare: _fillCart),
  ScreenCase("orders", AppRoutes.order, prepare: _placeOrder),
  const ScreenCase("no orders", AppRoutes.order),
  const ScreenCase("search", AppRoutes.search),
  const ScreenCase("all brands", AppRoutes.allBrands),
  ScreenCase(
    "all products",
    AppRoutes.allProducts,
    arguments: (c) => AllProductsArgs(
      title: "Popular Products",
      products: _catalog(c).products,
    ),
  ),
  ScreenCase(
    "brand products",
    AppRoutes.brandProducts,
    arguments: (c) => _catalog(c).brands.first,
  ),
  ScreenCase(
    "category",
    AppRoutes.subCategories,
    arguments: (c) => _catalog(c).categories.first,
  ),
  const ScreenCase("user profile", AppRoutes.userProfile),
  const ScreenCase("addresses", AppRoutes.address),
  const ScreenCase("add address", AppRoutes.addNewAddress),
  ScreenCase("help page", AppRoutes.storePage, arguments: (_) => "help"),
  ScreenCase("privacy page", AppRoutes.storePage, arguments: (_) => "privacy"),
  const ScreenCase("payment methods", AppRoutes.paymentMethods),
  const ScreenCase("my coupons", AppRoutes.myCoupons),
  const ScreenCase("notifications", AppRoutes.notifications),
  const ScreenCase("account privacy", AppRoutes.accountPrivacy),
];

extension on ScreenCase {
  ScreenCase copyWithTab(String label) =>
      ScreenCase(name, route, afterOpen: _tab(label));
}

void main() {
  for (final brightness in Brightness.values) {
    for (final textScale in textScales) {
      for (final device in devices) {
        testWidgets("${brightness.name} | text x$textScale | $device", (
          tester,
        ) async {
          addTearDown(() => resetView(tester));
          final failures = <String>[];
          for (final screen in screens) {
            final errors = await pumpScreen(
              tester,
              screen: screen,
              device: device,
              textScale: textScale,
              brightness: brightness,
            );
            failures.addAll(errors.map((e) => "${screen.name}: $e"));
          }
          expect(failures, isEmpty, reason: failures.join("\n"));
        });
      }
    }
  }
}
