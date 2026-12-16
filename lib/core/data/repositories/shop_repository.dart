import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/core/data/models/banner_model.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/models/review_model.dart';

/// Everything the UI needs from the store catalogue.
///
/// The app depends on this contract only, so the local JSON source can be
/// replaced by Firebase or a REST API without touching any screen or cubit.
abstract class ShopRepository {
  Future<CatalogData> fetchCatalog();
}

class CatalogData {
  final List<CategoryModel> categories;
  final List<BrandModel> brands;
  final List<ProductModel> products;
  final List<ReviewModel> reviews;

  /// Active home banners; empty means the bundled ones are shown.
  final List<BannerModel> banners;

  /// Tax and shipping set by the admin (defaults until then).
  final StoreSettings settings;

  const CatalogData({
    required this.categories,
    required this.brands,
    required this.products,
    required this.reviews,
    this.banners = const [],
    this.settings = const StoreSettings(),
  });
}
