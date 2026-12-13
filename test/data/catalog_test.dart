import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/repositories/local_shop_repository.dart';

void main() {
  final raw = File("assets/data/catalog.json").readAsStringSync();
  final catalog = LocalShopRepository.parseCatalog(raw);

  group("catalog.json", () {
    test("parses every section", () {
      expect(catalog.products, isNotEmpty);
      expect(catalog.brands, isNotEmpty);
      expect(catalog.categories, isNotEmpty);
      expect(catalog.reviews, isNotEmpty);
    });

    test("every product points to an existing brand and category", () {
      final brandIds = catalog.brands.map((b) => b.id).toSet();
      final categoryIds = catalog.categories.map((c) => c.id).toSet();
      for (final product in catalog.products) {
        expect(brandIds, contains(product.brandId), reason: product.id);
        for (final id in product.categoryIds) {
          expect(categoryIds, contains(id), reason: product.id);
        }
      }
    });

    test("every image path in the catalogue exists", () {
      final paths = [
        ...catalog.products.expand((p) => p.images),
        ...catalog.brands.map((b) => b.image),
        ...catalog.categories.expand((c) => [c.image, c.banner]),
      ];
      for (final path in paths) {
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    });

    test("product ids are unique", () {
      final ids = catalog.products.map((p) => p.id).toList();
      expect(ids.toSet().length, ids.length);
    });
  });

  group("ProductModel pricing", () {
    ProductModel product({
      double price = 200,
      double salePrice = 150,
      int stock = 3,
    }) {
      return ProductModel(
        id: "x",
        title: "Test",
        brandId: "b",
        categoryIds: const ["c"],
        price: price,
        salePrice: salePrice,
        stock: stock,
        images: const ["image.png"],
      );
    }

    test("uses the sale price when it is lower", () {
      expect(product().finalPrice, 150);
      expect(product().discountPercentage, 25);
    });

    test("ignores a sale price of zero", () {
      final p = product(salePrice: 0);
      expect(p.isOnSale, isFalse);
      expect(p.finalPrice, 200);
      expect(p.discountPercentage, 0);
    });

    test("is out of stock when stock is zero", () {
      expect(product(stock: 0).inStock, isFalse);
    });
  });
}
