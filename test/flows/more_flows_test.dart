import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/vertical_product_card.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/all_products/presentation/screens/all_products_screen.dart';
import 'package:yas_martix/features/authentication/presentation/screens/login_screen.dart';
import 'package:yas_martix/features/personalization/cubits/address_cubit/address_cubit.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_backend.dart';
import '../helpers/ui_checks.dart';

/// More whole journeys: onboarding, sorting, profile edits, addresses,
/// categories and brands, each tapped like a user.
void main() {
  Future<void> start(
    WidgetTester tester, {
    String route = AppRoutes.navigationMenu,
    dynamic deps,
  }) async {
    tester.view.physicalSize = devices[2].size;
    tester.view.devicePixelRatio = 1;
    addTearDown(() => resetView(tester));
    await pumpApp(tester, initialRoute: route, dependencies: deps);
  }

  BuildContext ctx(WidgetTester tester) =>
      tester.element(find.byType(Navigator).first);

  Future<void> open(WidgetTester tester, String route, [Object? args]) async {
    Navigator.of(ctx(tester)).pushNamed(route, arguments: args);
    await settle(tester);
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets("onboarding: Skip goes to the last page, then to login", (
    tester,
  ) async {
    await start(
      tester,
      route: AppRoutes.onboardingScreens,
      deps: testDependencies(signedIn: false),
    );
    await tester.tap(find.text("Skip"));
    await settle(tester);
    // The round button on the last page opens the login.
    await tester.tap(find.byType(ElevatedButton).last);
    await settle(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(uiProblems(tester), isEmpty);
    await finish(tester);
  });

  testWidgets("all products: sort by lower and higher price", (tester) async {
    await start(tester);
    final products =
        (ctx(tester).read<CatalogCubit>().state as CatalogLoaded).data.products;
    await open(
      tester,
      AppRoutes.allProducts,
      AllProductsArgs(title: "Popular Products", products: products),
    );

    Future<void> sortBy(String label) async {
      await tester.tap(find.byIcon(Iconsax.sort).first);
      await settle(tester);
      await tester.tap(find.text(label).last);
      await settle(tester);
    }

    String firstCardTitle() {
      final card = find.byType(VerticalProductCard).first;
      final texts = tester
          .widgetList<Text>(
            find.descendant(of: card, matching: find.byType(Text)),
          )
          .map((t) => t.data ?? "")
          .toList();
      return texts.firstWhere(
        (t) => products.any((p) => p.title == t),
        orElse: () => "",
      );
    }

    final byPrice = [...products]
      ..sort((a, b) => a.finalPrice.compareTo(b.finalPrice));
    await sortBy("Lower Price");
    expect(firstCardTitle(), byPrice.first.title);
    await sortBy("Higher Price");
    expect(firstCardTitle(), byPrice.last.title);
    await finish(tester);
  });

  testWidgets("profile: edit the first name, empty is refused", (tester) async {
    final users = FakeUserRepository();
    await start(tester, deps: testDependencies(users: users));
    await open(tester, AppRoutes.userProfile);
    await tester.tap(find.text("First Name").first);
    await settle(tester);
    expect(find.text("Edit First Name"), findsOneWidget);
    final field = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(field, "");
    await tester.tap(find.text("Save"));
    await settle(tester);
    expect(find.text("Edit First Name"), findsOneWidget, reason: "kept open");
    await tester.enterText(field, "Mona");
    await tester.tap(find.text("Save"));
    await settle(tester);
    expect(users.users[demoUser.id]!.firstName, "Mona");
    await finish(tester);
  });

  testWidgets("addresses: delete asks first; Cancel keeps it", (tester) async {
    await start(tester);
    await open(tester, AppRoutes.address);
    final cubit = ctx(tester).read<AddressCubit>();
    final before = cubit.state.addresses.length;
    expect(before, greaterThan(0));
    await tester.tap(find.byTooltip("Delete address").first);
    await settle(tester);
    expect(find.text("Delete address?"), findsOneWidget);
    await tester.tap(find.text("Cancel"));
    await settle(tester);
    expect(cubit.state.addresses.length, before);
    await tester.tap(find.byTooltip("Delete address").first);
    await settle(tester);
    await tester.tap(find.text("Delete"));
    await settle(tester);
    expect(cubit.state.addresses.length, before - 1);
    await finish(tester);
  });

  testWidgets("store: category tabs and a brand's products", (tester) async {
    await start(tester);
    await tester.tap(find.text("Store").last);
    await settle(tester);
    final data = (ctx(tester).read<CatalogCubit>().state as CatalogLoaded).data;
    final second = data.categories[1];
    await tester.tap(find.text(second.name).first);
    await settle(tester);
    expect(find.text("You might like"), findsWidgets);
    expect(uiProblems(tester), isEmpty);

    await open(tester, AppRoutes.brandProducts, data.brands.first);
    final count = data.products
        .where((p) => p.brandId == data.brands.first.id)
        .length;
    expect(find.byType(VerticalProductCard), findsAtLeastNWidgets(1));
    expect(count, greaterThan(0));
    await finish(tester);
  });
}
