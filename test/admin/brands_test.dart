import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/features/brands/cubit/brand_form_cubit.dart';
import 'package:yas_martix/admin/features/brands/cubit/brands_cubit.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_backend.dart';
import '../widgets/widget_test_helpers.dart';
import 'admin_screens_test.dart' show close, pumpAdmin;

const _shoes = CategoryModel(
  id: "shoes",
  name: "Shoes",
  image: "a.png",
  banner: "",
);
const _sports = CategoryModel(
  id: "sports",
  name: "Sports",
  image: "a.png",
  banner: "",
);
const _nike = BrandModel(
  id: "nike",
  name: "Nike",
  image: "assets/icons/brands/nike.png",
  isFeatured: true,
  categoryIds: ["shoes", "sports"],
);
const _zara = BrandModel(
  id: "zara",
  name: "ZARA",
  image: "assets/icons/brands/zara-logo.png",
);

void main() {
  group("BrandsCubit", () {
    late FakeAdminRepository admin;
    late FakeCrudRepository<BrandModel> repo;
    late BrandsCubit cubit;

    setUp(() async {
      admin = FakeAdminRepository();
      repo = fakeBrands([_nike, _zara]);
      cubit = BrandsCubit(
        repository: repo,
        categoryRepository: fakeCategories([_shoes, _sports]),
        adminRepository: admin,
      );
      await cubit.load();
    });

    test("loads brands with their category names", () {
      expect(cubit.state.all.length, 2);
      expect(cubit.categoryNames(_nike), ["Shoes", "Sports"]);
      expect(cubit.categoryNames(_zara), isEmpty);
    });

    test("search matches the name or a category", () {
      cubit.search("spor");
      expect(cubit.state.visible.map((b) => b.id), ["nike"]);
      cubit.search("za");
      expect(cubit.state.visible.map((b) => b.id), ["zara"]);
    });

    test("a brand used by products is not deleted", () async {
      admin.productsOfBrand["nike"] = 1;
      expect(await cubit.delete([_nike]), contains("used by 1 product."));
      expect(repo.items.length, 2);
      expect(await cubit.delete([_zara]), isNull);
      expect(repo.items.single.id, "nike");
    });
  });

  group("BrandFormCubit", () {
    test("unique names; categories saved in catalogue order", () async {
      final repo = fakeBrands([_nike]);
      final cubit = BrandFormCubit(
        repository: repo,
        existing: [_nike],
        categories: const [_shoes, _sports],
      );
      expect(cubit.validateName("nike"), contains("already exists"));

      await cubit.save(
        name: "Adidas",
        image: "a.png",
        categoryIds: {"sports", "shoes", "deleted-category"},
        isFeatured: false,
      );
      expect(cubit.state.saved!.categoryIds, ["shoes", "sports"]);
      expect(repo.items.length, 2);
    });
  });

  group("catalogue import", () {
    test("brands get the categories of their products", () async {
      final db = FakeFirebaseFirestore();
      final sample = await FakeShopRepository().fetchCatalog();
      await FirestoreAdminRepository(db: db).importCatalog(sample);

      final brand = sample.brands.first;
      final expected = {
        for (final p in sample.products)
          if (p.brandId == brand.id) ...p.categoryIds,
      };
      final doc = (await db.collection("brands").doc(brand.id).get()).data()!;
      expect((doc["categoryIds"] as List).toSet(), expected);
      expect(expected, isNotEmpty);
    });
  });

  group("brands pages", () {
    Future<FakeCrudRepository<BrandModel>> open(WidgetTester tester) async {
      final repo = fakeBrands([
        _nike.copyWith(createdAt: DateTime(2026, 12, 1)),
        _zara.copyWith(createdAt: DateTime(2026, 12, 2)),
      ]);
      await pumpAdmin(
        tester,
        deps: adminTestDependencies(
          auth: FakeAuthRepository(signedIn: true),
          categories: fakeCategories([_shoes, _sports]),
          brands: repo,
        ),
      );
      await tester.tap(find.text("Brands"));
      await settle(tester);
      return repo;
    }

    testWidgets("the table shows each brand's categories as chips", (
      tester,
    ) async {
      await open(tester);
      expect(find.text("Nike"), findsOneWidget);
      expect(find.widgetWithText(Chip, "Shoes"), findsOneWidget);
      expect(find.widgetWithText(Chip, "Sports"), findsOneWidget);
      await close(tester);
    });

    testWidgets("create a brand with two categories", (tester) async {
      final repo = await open(tester);
      await tester.tap(find.text("Create New Brand"));
      await settle(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, "Brand Name"),
        "Adidas",
      );
      await tester.tap(find.widgetWithText(FilterChip, "Shoes"));
      await tester.tap(find.widgetWithText(FilterChip, "Sports"));
      await tester.tap(find.text("Choose image"));
      await settle(tester);
      await tester.tap(find.bySemanticsLabel("adidas-logo.png"));
      await settle(tester);
      await tester.tap(find.textContaining(RegExp(r"^Add( \(\d+\))?$")).last);
      await settle(tester);
      await tester.tap(find.text("Create"));
      await settle(tester);

      final saved = repo.items.firstWhere((b) => b.name == "Adidas");
      expect(saved.categoryIds, ["shoes", "sports"]);
      expect(saved.image, endsWith("adidas-logo.png"));
      expect(find.text("Brand created"), findsOneWidget);
      expect(find.text("Adidas"), findsOneWidget);
      await close(tester);
    });

    testWidgets("edit removes a category", (tester) async {
      final repo = await open(tester);
      await tester.tap(find.byTooltip("Edit").first);
      await settle(tester);
      await tester.tap(find.widgetWithText(FilterChip, "Sports"));
      await tester.tap(find.text("Update"));
      await settle(tester);
      expect(repo.items.firstWhere((b) => b.id == "nike").categoryIds, [
        "shoes",
      ]);
      await close(tester);
    });

    testWidgets("a brand form from the address bar opens the list", (
      tester,
    ) async {
      await pumpAdmin(
        tester,
        deps: adminTestDependencies(auth: FakeAuthRepository(signedIn: true)),
      );
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushReplacementNamed(AdminRoutes.createBrand);
      await settle(tester);
      expect(find.text("Create New Brand"), findsOneWidget);
      await close(tester);
    });
  });
}
