import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/models/review_model.dart';
import 'package:yas_martix/core/data/repositories/shop_repository.dart';

/// Reads the catalogue from `assets/data/catalog.json`.
class LocalShopRepository implements ShopRepository {
  static const String _catalogPath = "assets/data/catalog.json";

  final AssetBundle _bundle;

  LocalShopRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  @override
  Future<CatalogData> fetchCatalog() async {
    final raw = await _bundle.loadString(_catalogPath);
    return parseCatalog(raw);
  }

  /// Public so it can be unit tested without the asset bundle.
  static CatalogData parseCatalog(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;

    List<T> parse<T>(String key, T Function(Map<String, dynamic>) fromJson) {
      return (json[key] as List)
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return CatalogData(
      categories: parse("categories", CategoryModel.fromJson),
      brands: parse("brands", BrandModel.fromJson),
      products: parse("products", ProductModel.fromJson),
      reviews: parse("reviews", ReviewModel.fromJson),
    );
  }
}
