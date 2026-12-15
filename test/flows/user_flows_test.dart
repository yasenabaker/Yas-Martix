import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/core/common/widgets/products/cart/coupon_code.dart';
import 'package:yas_martix/core/common/widgets/products/favorite_icon.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/cart_menu_icon.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/vertical_product_card.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/features/bottom_nav_bar/navigation_menu.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:yas_martix/features/order/cubits/order_cubit/order_cubit.dart';
import 'package:yas_martix/features/personalization/cubits/address_cubit/address_cubit.dart';
import 'package:yas_martix/features/product_details/cubits/reviews_cubit/reviews_cubit.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/star_rating_input.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/write_review_form.dart';
import 'package:yas_martix/features/wishlist/cubits/wishlist_cubit/wishlist_cubit.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_backend.dart';

/// Whole user journeys through the real app: real router, cubits, themes
/// and screens, with the bundled catalogue. Each test taps like a user.
void main() {
  BuildContext appContext(WidgetTester tester) =>
      tester.element(find.byType(Navigator).first);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> startOnIphone(
    WidgetTester tester, {
    String route = AppRoutes.navigationMenu,
  }) async {
    tester.view.physicalSize = devices[2].size;
    tester.view.devicePixelRatio = 1;
    addTearDown(() => resetView(tester));
    await pumpApp(tester, initialRoute: route);
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets("buy: product -> add to cart -> coupon -> place order", (
    tester,
  ) async {
    await startOnIphone(tester);

    await tap(tester, find.byType(VerticalProductCard).first);
    await tap(tester, find.text("Add To Cart"));
    expect(appContext(tester).read<CartCubit>().state.itemsCount, 1);

    // Back home, where the cart icon shows the new item.
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await settle(tester);
    expect(
      find.descendant(
        of: find.byType(CartCounterIcon),
        matching: find.text("1"),
      ),
      findsOneWidget,
    );
    await tap(tester, find.byType(CartCounterIcon).first);
    await tap(tester, find.textContaining("Checkout \$"));

    await tester.enterText(
      find.descendant(
        of: find.byType(CouponCode),
        matching: find.byType(TextField),
      ),
      "YAS10",
    );
    await tap(tester, find.text("Apply"));
    expect(find.textContaining("10%"), findsWidgets);

    await tap(tester, find.textContaining("Place Order \$"));
    expect(find.text("Continue Shopping"), findsOneWidget);

    final context = appContext(tester);
    expect(context.read<OrderCubit>().state.orders.length, 1);
    expect(context.read<CartCubit>().state.isEmpty, isTrue);

    await tap(tester, find.text("Continue Shopping"));
    expect(find.byType(NavigationMenu), findsOneWidget);
    await finish(tester);
  });

  testWidgets("login: empty form shows errors, valid form opens the store", (
    tester,
  ) async {
    await startOnIphone(tester, route: AppRoutes.loginScreen);

    await tap(tester, find.text("Sign In"));
    expect(find.text("Email is required"), findsOneWidget);
    expect(find.text("Password is required"), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, "E-Mail"),
      "yassin@yasmartix.com",
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, "Password"),
      "Secret#123",
    );
    await settle(tester);
    // Errors clear as soon as the input is fixed.
    expect(find.text("Email is required"), findsNothing);

    await tap(tester, find.text("Sign In"));
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    expect(find.byType(NavigationMenu), findsOneWidget);
    await finish(tester);
  });

  testWidgets("login: a wrong password shows a readable error and stays", (
    tester,
  ) async {
    await startOnIphone(tester, route: AppRoutes.loginScreen);

    await tester.enterText(
      find.widgetWithText(TextFormField, "E-Mail"),
      demoEmail,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, "Password"),
      "Wrong#123",
    );
    await tap(tester, find.text("Sign In"));

    expect(find.text("Incorrect email or password."), findsOneWidget);
    expect(find.byType(NavigationMenu), findsNothing);
    await finish(tester);
  });

  testWidgets("sign up -> verify email -> success -> store", (tester) async {
    final auth = FakeAuthRepository();
    tester.view.physicalSize = devices[2].size;
    tester.view.devicePixelRatio = 1;
    addTearDown(() => resetView(tester));
    await pumpApp(
      tester,
      initialRoute: AppRoutes.signUpScreen,
      dependencies: testDependencies(auth: auth),
    );

    Future<void> type(String label, String text) =>
        tester.enterText(find.widgetWithText(TextFormField, label), text);
    await type("First Name", "Sara");
    await type("Last Name", "Ali");
    await type("Username", "sara");
    await type("E-Mail", "sara@mail.com");
    await type("Phone Number", "01011112222");
    await type("Password", "Strong#123");
    await tap(tester, find.byType(Checkbox));
    await tap(tester, find.text("Sign Up"));

    expect(find.text("sara@mail.com"), findsOneWidget);
    expect(auth.verificationEmailsSent, 1);

    // Continue before clicking the link: explained, no navigation.
    await tap(tester, find.text("Continue"));
    expect(find.textContaining("not verified"), findsOneWidget);

    // The user clicks the link; the screen's timer notices it.
    auth.verifyEmail("sara@mail.com");
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    expect(find.text("Your account successfully created!"), findsOneWidget);

    await tap(tester, find.text("Continue"));
    expect(find.byType(NavigationMenu), findsOneWidget);
    await finish(tester);
  });

  testWidgets("forgot password sends the email and opens the sent screen", (
    tester,
  ) async {
    final auth = FakeAuthRepository();
    tester.view.physicalSize = devices[2].size;
    tester.view.devicePixelRatio = 1;
    addTearDown(() => resetView(tester));
    await pumpApp(
      tester,
      initialRoute: AppRoutes.forgetPassword,
      dependencies: testDependencies(auth: auth),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, "E-Mail"),
      demoEmail,
    );
    await tap(tester, find.text("Submit"));

    expect(auth.resetEmailsSent, [demoEmail]);
    expect(find.text("Password reset email sent"), findsOneWidget);
    await finish(tester);
  });

  testWidgets("cart belongs to the user: gone after sign-out, back after "
      "signing in again", (tester) async {
    await startOnIphone(tester);
    final context = appContext(tester);

    await tap(tester, find.byType(VerticalProductCard).first);
    await tap(tester, find.text("Add To Cart"));
    expect(context.read<CartCubit>().state.itemsCount, 1);

    await context.read<AuthCubit>().logout();
    await settle(tester);
    expect(context.read<CartCubit>().state.isEmpty, isTrue);

    await context.read<AuthCubit>().login(
      email: demoEmail,
      password: demoPassword,
    );
    await settle(tester);
    expect(context.read<CartCubit>().state.itemsCount, 1);
    await finish(tester);
  });

  testWidgets("a failed order shows why and keeps the cart", (tester) async {
    final network = FakeNetworkInfo();
    tester.view.physicalSize = devices[2].size;
    tester.view.devicePixelRatio = 1;
    addTearDown(() => resetView(tester));
    await pumpApp(tester, dependencies: testDependencies(network: network));

    await tap(tester, find.byType(VerticalProductCard).first);
    await tap(tester, find.text("Add To Cart"));
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await settle(tester);
    await tap(tester, find.byType(CartCounterIcon).first);
    await tap(tester, find.textContaining("Checkout \$"));

    network.connected = false;
    await tap(tester, find.textContaining("Place Order \$"));

    expect(find.text("Order not placed"), findsOneWidget);
    expect(find.textContaining("internet"), findsOneWidget);
    final context = appContext(tester);
    expect(context.read<CartCubit>().state.itemsCount, 1);
    expect(context.read<OrderCubit>().state.orders, isEmpty);
    await finish(tester);
  });

  testWidgets("wishlist: heart adds, wishlist tab lists it, heart removes", (
    tester,
  ) async {
    await startOnIphone(tester);

    await tap(tester, find.byType(FavoriteIcon).first);
    final wishlist = appContext(tester).read<WishlistCubit>();
    expect(wishlist.state.productIds.length, 1);

    await tap(tester, find.text("Wishlist").last);
    expect(find.byType(VerticalProductCard), findsOneWidget);

    await tap(tester, find.byType(FavoriteIcon).first);
    expect(wishlist.state.productIds, isEmpty);
    expect(find.byType(VerticalProductCard), findsNothing);
    await finish(tester);
  });

  testWidgets("address: errors on empty save, new address saved and selected", (
    tester,
  ) async {
    await startOnIphone(tester, route: AppRoutes.addNewAddress);
    final addresses = appContext(tester).read<AddressCubit>();
    final before = addresses.state.addresses.length;

    await tap(tester, find.text("Save"));
    expect(find.text("Name is required"), findsOneWidget);
    expect(addresses.state.addresses.length, before);

    const values = {
      "Name": "Mona Hassan",
      "Phone Number": "01012345678",
      "Street": "15 Nile Street",
      "Postal Code": "11511",
      "City": "Giza",
      "State": "Giza",
      "Country": "Egypt",
    };
    for (final entry in values.entries) {
      await tester.enterText(
        find.widgetWithText(TextFormField, entry.key),
        entry.value,
      );
    }
    await tap(tester, find.text("Save"));

    expect(addresses.state.addresses.length, before + 1);
    expect(addresses.state.selectedAddress!.name, "Mona Hassan");
    await finish(tester);
  });

  testWidgets("reviews: write from product page, count grows once, then edit", (
    tester,
  ) async {
    await startOnIphone(tester);

    await tap(tester, find.byType(VerticalProductCard).first);
    final countBefore = RegExp(r"Reviews \((\d+)\)");
    final label = find.textContaining(countBefore);
    final before = int.parse(
      countBefore.firstMatch(tester.widget<Text>(label).data!)!.group(1)!,
    );

    await tap(tester, label);
    await tap(tester, find.text("Write a Review"));
    await tap(
      tester,
      find
          .descendant(
            of: find.byType(StarRatingInput),
            matching: find.byType(Icon),
          )
          .at(3),
    );
    await tester.enterText(
      find.byKey(WriteReviewForm.commentFieldKey),
      "Great shoes, very light.",
    );
    await tap(tester, find.byKey(WriteReviewForm.submitButtonKey));

    expect(find.text("Great shoes, very light."), findsOneWidget);
    expect(find.text("Edit Your Review"), findsOneWidget);

    await tap(tester, find.text("Edit Your Review"));
    expect(find.text("Update Review"), findsOneWidget);
    await tester.enterText(
      find.byKey(WriteReviewForm.commentFieldKey),
      "Still great after a month.",
    );
    await tap(tester, find.byKey(WriteReviewForm.submitButtonKey));

    final reviews = appContext(tester).read<ReviewsCubit>().state.userReviews;
    expect(reviews.length, 1);
    expect(reviews.single.comment, "Still great after a month.");
    expect(reviews.single.rating, 4);

    // Back on the product page the count grew by one, not two.
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await settle(tester);
    expect(find.text("Reviews (${before + 1})"), findsOneWidget);
    await finish(tester);
  });
}
