import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/features/products/cubit/product_form_cubit.dart';
import 'package:yas_martix/admin/features/products/cubit/products_cubit.dart';
import 'package:yas_martix/admin/features/products/presentation/screens/products_screen.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/cart_item_model.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/models/product_variation_model.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:yas_martix/features/product_details/cubits/product_details_cubit/product_details_cubit.dart';

import '../helpers/fake_backend.dart';
import '../helpers/app_test_harness.dart';
import 'admin_screens_test.dart' show close, pumpAdmin;

const _shoes = CategoryModel(
  id: "shoes",
  name: "Shoes",
  image: "a.png",
  banner: "",
);
const _nike = BrandModel(
  id: "nike",
  name: "Nike",
  image: "assets/icons/brands/nike.png",
);
const _zara = BrandModel(
  id: "zara",
  name: "ZARA",
  image: "assets/icons/brands/zara-logo.png",
);

const _shirt = ProductModel(
  id: "p1",
  title: "Linen Shirt",
  brandId: "zara",
  categoryIds: ["shoes"],
  price: 40,
  stock: 7,
  images: ["assets/images/products/NikeAirMax.png"],
);

/// Black 42 has its own price; White 42 is on sale; Black 43 is sold out.
const _sneaker = ProductModel(
  id: "p2",
  title: "Air Runner",
  description: "A light runner with a soft sole and a breathable upper.",
  brandId: "nike",
  categoryIds: ["shoes"],
  price: 100,
  stock: 5,
  images: ["assets/images/products/NikeAirMax.png"],
  colors: ["Black", "White"],
  sizes: ["EU 42", "EU 43"],
  variations: [
    ProductVariationModel(color: "Black", size: "EU 42", stock: 3, price: 120),
    ProductVariationModel(color: "Black", size: "EU 43", stock: 0),
    ProductVariationModel(
      color: "White",
      size: "EU 42",
      stock: 2,
      salePrice: 80,
      price: 100,
    ),
  ],
);

ProductInput _input({
  String title = "Runner",
  String description = "A light running shoe for every day.",
  String price = "100",
  String salePrice = "",
  String stock = "5",
  bool variable = false,
  List<ProductVariationModel> variations = const [],
  List<String> images = const ["a.png"],
  String brandId = "nike",
  Set<String> categoryIds = const {"shoes"},
}) => ProductInput(
  title: title,
  description: description,
  price: price,
  salePrice: salePrice,
  stock: stock,
  isVariable: variable,
  variations: variations,
  images: images,
  brandId: brandId,
  categoryIds: categoryIds,
);

/// The form is long: scroll a button into view before tapping it.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}

void main() {
  test("a product needs a description the app can show", () {
    expect(ProductFormCubit.validateDescription(""), isNotNull);
    expect(ProductFormCubit.validateDescription("Too short"), isNotNull);
    expect(
      ProductFormCubit.validateDescription("A light shoe for every day."),
      isNull,
    );
  });

  group("ProductModel variations (customer app)", () {
    test("stock and price follow the colour and size", () {
      expect(_sneaker.stockFor("Black", "EU 42"), 3);
      expect(_sneaker.finalPriceFor("Black", "EU 42"), 120);
      expect(_sneaker.finalPriceFor("White", "EU 42"), 80);
      expect(_sneaker.priceFor("White", "EU 42"), 100);
      expect(_sneaker.stockFor("White", "EU 43"), 0, reason: "not for sale");
      expect(_shirt.stockFor(null, null), 7);
      expect(_shirt.finalPriceFor(null, null), 40);
    });

    test("saved and read back unchanged", () {
      final back = ProductModel.fromJson({..._sneaker.toJson(), "id": "p2"});
      expect(back.variations.length, 3);
      expect(back.variationFor("White", "EU 42")!.salePrice, 80);
      expect(back.isPublished, isTrue);
      final old = ProductModel.fromJson({
        "id": "x",
        "title": "Old",
        "brandId": "b",
        "categoryIds": ["c"],
        "price": 10,
        "stock": 3,
        "images": ["a.png"],
      });
      expect(old.isVariable, isFalse);
      expect(old.isPublished, isTrue, reason: "older documents stay visible");
    });

    test("the cart uses the variation's price and stock", () {
      final cart = CartCubit();
      cart.addToCart(_sneaker, color: "Black", size: "EU 42", quantity: 10);
      expect(cart.state.items.single.quantity, 3);
      expect(cart.state.items.single.totalPrice, 360);
      cart.addToCart(_sneaker, color: "Black", size: "EU 43");
      expect(cart.state.items.length, 1, reason: "sold out is not added");
      const white = CartItemModel(
        product: _sneaker,
        color: "White",
        size: "EU 42",
        quantity: 2,
      );
      expect(white.totalPrice, 160);
    });

    test("product details: quantity fits the picked variation", () {
      final details = ProductDetailsCubit(_sneaker);
      expect(details.stock, 3);
      for (var i = 0; i < 5; i++) {
        details.increaseQuantity();
      }
      expect(details.state.quantity, 3);
      details.selectColor("White");
      expect(details.stock, 2);
      expect(details.state.quantity, 2);
      expect(details.finalPrice, 80);
      details.selectSize("EU 43");
      expect(details.stock, 0);
      expect(details.state.quantity, 0);
    });
  });

  group("ProductsCubit", () {
    late ProductsCubit cubit;

    setUp(() async {
      cubit = ProductsCubit(
        repository: fakeProducts([_shirt, _sneaker]),
        brandRepository: fakeBrands([_nike, _zara]),
        categoryRepository: fakeCategories([_shoes]),
      );
      await cubit.load();
    });

    test("search matches the title or the brand", () {
      cubit.search("zara");
      expect(cubit.state.visible.single.id, "p1");
      cubit.search("runner");
      expect(cubit.state.visible.single.id, "p2");
    });

    test("price shows the range of a variable product", () {
      expect(ProductsScreen.price(_shirt), r"$40");
      expect(ProductsScreen.price(_sneaker), r"$80 - $120");
    });

    test("sorts by stock", () {
      cubit.sort(ProductsCubit.stockColumn, true);
      expect(cubit.state.visible.map((p) => p.id), ["p2", "p1"]);
    });
  });

  group("ProductFormCubit", () {
    late FakeCrudRepository<ProductModel> repo;
    late ProductFormCubit cubit;

    setUp(() {
      repo = fakeProducts();
      cubit = ProductFormCubit(
        repository: repo,
        brands: const [_nike, _zara],
        categories: const [_shoes],
      );
    });

    test("checks every field", () {
      expect(cubit.validate(_input()), isNull);
      expect(cubit.validate(_input(title: " ")), contains("title"));
      expect(cubit.validate(_input(price: "0")), contains("price"));
      expect(cubit.validate(_input(salePrice: "100")), contains("lower"));
      expect(cubit.validate(_input(stock: "-1")), contains("stock"));
      expect(cubit.validate(_input(images: [])), contains("image"));
      expect(cubit.validate(_input(brandId: "gone")), contains("brand"));
      expect(cubit.validate(_input(categoryIds: {})), contains("category"));
      expect(cubit.validate(_input(variable: true)), contains("variation"));
      expect(
        cubit.validate(
          _input(
            variable: true,
            variations: const [
              ProductVariationModel(
                color: "Red",
                stock: 1,
                price: 50,
                salePrice: 60,
              ),
            ],
          ),
        ),
        contains("Red: sale price"),
      );
    });

    test("regenerating variations keeps what was typed", () {
      final first = ProductFormCubit.generateVariations(
        colors: ["Black"],
        sizes: ["EU 42"],
      );
      final typed = [first.single.copyWith(stock: 9, price: 130)];
      final next = ProductFormCubit.generateVariations(
        colors: ["Black", "White"],
        sizes: ["EU 42"],
        existing: typed,
      );
      expect(next.map((v) => v.label), ["Black / EU 42", "White / EU 42"]);
      expect(next.first.stock, 9);
      expect(next.first.price, 130);
      expect(next.last.stock, 0);
      expect(
        ProductFormCubit.generateVariations(
          colors: [],
          sizes: ["M"],
        ).single.label,
        "M",
      );
    });

    test(
      "a variable product's stock and options come from its variations",
      () async {
        await cubit.save(
          _input(
            variable: true,
            stock: "",
            variations: const [
              ProductVariationModel(color: "Black", size: "EU 42", stock: 3),
              ProductVariationModel(color: "White", size: "EU 42", stock: 4),
            ],
          ),
        );
        final saved = repo.items.single;
        expect(saved.stock, 7);
        expect(saved.colors, ["Black", "White"]);
        expect(saved.sizes, ["EU 42"]);
        expect(cubit.state.saved, isNotNull);
      },
    );

    test("editing keeps the rating, sales and date", () async {
      final original = _shirt.copyWith(
        soldQuantity: 4,
        createdAt: DateTime(2026, 12, 1),
      );
      repo.items.add(original);
      final edit = ProductFormCubit(
        repository: repo,
        brands: const [_nike, _zara],
        categories: const [_shoes],
        original: original,
      );
      await edit.save(_input(title: "Linen Shirt 2", brandId: "zara"));
      final saved = repo.items.single;
      expect(saved.title, "Linen Shirt 2");
      expect(saved.soldQuantity, 4);
      expect(saved.createdAt, DateTime(2026, 12, 1));
      expect(saved.id, "p1");
    });
  });

  group("products pages", () {
    Future<FakeCrudRepository<ProductModel>> open(WidgetTester tester) async {
      final repo = fakeProducts([
        _shirt.copyWith(createdAt: DateTime(2026, 12, 1), isPublished: false),
        _sneaker.copyWith(createdAt: DateTime(2026, 12, 2)),
      ]);
      await pumpAdmin(
        tester,
        deps: adminTestDependencies(
          auth: FakeAuthRepository(signedIn: true),
          categories: fakeCategories([_shoes]),
          brands: fakeBrands([_nike, _zara]),
          products: repo,
        ),
      );
      await tester.tap(find.text("Products"));
      await settle(tester);
      return repo;
    }

    testWidgets("the table shows stock, brand, price range and hidden", (
      tester,
    ) async {
      await open(tester);
      expect(find.text("Air Runner"), findsOneWidget);
      expect(find.text(r"$80 - $120"), findsOneWidget);
      expect(find.text("3 variations"), findsOneWidget);
      expect(find.text("Hidden"), findsOneWidget);
      expect(find.text("ZARA"), findsOneWidget);
      await close(tester);
    });

    testWidgets("create a single product", (tester) async {
      final repo = await open(tester);
      await tester.tap(find.text("Add Product"));
      await settle(tester);

      await tapVisible(tester, find.text("Add Product").last);
      expect(find.text("Product title is required."), findsWidgets);
      expect(repo.items.length, 2);

      await tester.enterText(
        find.widgetWithText(TextFormField, "Product Title"),
        "Trail Shoe",
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, "Product Description"),
        "A grippy trail shoe for rocky paths.",
      );
      await tester.enterText(find.widgetWithText(TextFormField, "Price"), "90");
      await tester.enterText(find.widgetWithText(TextFormField, "Stock"), "6");
      await tapVisible(tester, find.bySemanticsLabel(RegExp("^Add image")));
      await tester.tap(find.bySemanticsLabel("NikeAirMax.png"));
      await settle(tester);
      await tester.tap(find.textContaining(RegExp(r"^Add( \(\d+\))?$")).last);
      await settle(tester);
      await tapVisible(tester, find.byType(DropdownButtonFormField<String>));
      await tester.tap(find.text("Nike").last);
      await settle(tester);
      await tester.tap(find.widgetWithText(FilterChip, "Shoes"));
      await tapVisible(tester, find.text("Add Product").last);

      final saved = repo.items.firstWhere((p) => p.title == "Trail Shoe");
      expect(saved.price, 90);
      expect(saved.stock, 6);
      expect(saved.brandId, "nike");
      expect(saved.images.single, endsWith("NikeAirMax.png"));
      expect(find.text("Product created"), findsOneWidget);
      expect(find.text("Trail Shoe"), findsOneWidget);
      await close(tester);
    });

    testWidgets("edit a variable product's stock", (tester) async {
      final repo = await open(tester);
      await tester.tap(find.byTooltip("Edit").last);
      await settle(tester);
      expect(find.text("Variations (3)"), findsOneWidget);
      final stock = find.widgetWithText(TextFormField, "Stock");
      await tester.ensureVisible(stock.first);
      await tester.enterText(stock.first, "10");
      await tapVisible(tester, find.text("Save Changes"));
      final saved = repo.items.firstWhere((p) => p.id == "p2");
      expect(saved.variationFor("Black", "EU 42")!.stock, 10);
      expect(saved.stock, 12);
      await close(tester);
    });

    testWidgets("a product form from the address bar opens the list", (
      tester,
    ) async {
      await pumpAdmin(
        tester,
        deps: adminTestDependencies(auth: FakeAuthRepository(signedIn: true)),
      );
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushReplacementNamed(AdminRoutes.editProduct);
      await settle(tester);
      expect(find.text("Add Product"), findsOneWidget);
      await close(tester);
    });
  });
}
