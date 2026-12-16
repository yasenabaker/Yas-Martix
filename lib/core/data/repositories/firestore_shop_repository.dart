import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/core/data/models/banner_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/repositories/shop_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';
import 'package:yas_martix/core/utils/logging/logger.dart';

/// Reads the catalogue from Firestore once per app start (course video 42:
/// fetch once, filter in memory), so moving between screens costs no reads.
///
/// Until the admin imports a catalogue, Firestore has no products and the
/// bundled sample in [fallback] is shown instead. Reviews still come from
/// [fallback] until they move to Firestore.
class FirestoreShopRepository implements ShopRepository {
  static const String categories = "categories";
  static const String brands = "brands";
  static const String products = "products";

  final FirebaseFirestore _db;
  final ShopRepository fallback;

  FirestoreShopRepository({FirebaseFirestore? db, required this.fallback})
    : _db = db ?? FirebaseFirestore.instance;

  /// The document id becomes the model's `id`.
  Future<List<T>> _read<T>(
    String collection,
    T Function(Map<String, dynamic> json) fromJson, {
    String? onlyWhereTrue,
  }) async {
    // The rules only let customers read published products and active
    // banners, so the query asks for exactly those.
    Query<Map<String, dynamic>> query = _db.collection(collection);
    if (onlyWhereTrue != null) {
      query = query.where(onlyWhereTrue, isEqualTo: true);
    }
    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => fromJson({...doc.data(), "id": doc.id}))
        .toList();
  }

  @override
  Future<CatalogData> fetchCatalog() async {
    try {
      final results = await Future.wait([
        _read(categories, CategoryModel.fromJson),
        _read(brands, BrandModel.fromJson),
        _read(products, ProductModel.fromJson, onlyWhereTrue: "isPublished"),
        _read(
          "banners",
          (json) => BannerModel.fromJson(json["id"] as String, json),
          onlyWhereTrue: "active",
        ),
      ]);
      final sample = await fallback.fetchCatalog();
      final settings = StoreSettings.fromJson(
        (await _db.collection("settings").doc("store").get()).data(),
      );
      final productList = results[2] as List<ProductModel>;
      if (productList.isEmpty) {
        YLoggerHelper.info("Firestore catalogue is empty: showing the sample.");
        return CatalogData(
          categories: sample.categories,
          brands: sample.brands,
          products: sample.products,
          reviews: sample.reviews,
          settings: settings,
        );
      }
      return CatalogData(
        categories: results[0] as List<CategoryModel>,
        brands: results[1] as List<BrandModel>,
        // Hidden products stay in the admin panel only.
        products: productList.where((p) => p.isPublished).toList(),
        reviews: sample.reviews,
        banners: [
          for (final b in results[3] as List<BannerModel>)
            if (b.active && b.image.isNotEmpty) b,
        ],
        settings: settings,
      );
    } catch (error) {
      throw AppException.from(error);
    }
  }
}
