part of 'catalog_cubit.dart';

sealed class CatalogState {}

final class CatalogInitial extends CatalogState {}

final class CatalogLoading extends CatalogState {}

final class CatalogError extends CatalogState {
  final String message;

  CatalogError(this.message);
}

final class CatalogLoaded extends CatalogState {
  final CatalogData data;

  CatalogLoaded(this.data);

  List<ProductModel> get products => data.products;
  List<BrandModel> get brands => data.brands;
  List<ReviewModel> get reviews => data.reviews;

  /// Only categories that actually contain products.
  List<CategoryModel> get categories => data.categories
      .where((category) => productsByCategory(category.id).isNotEmpty)
      .toList();

  List<ProductModel> get featuredProducts =>
      products.where((product) => product.isFeatured).toList();

  List<BrandModel> get featuredBrands =>
      brands.where((brand) => brand.isFeatured).toList();

  BrandModel brandOf(ProductModel product) =>
      brands.firstWhere((brand) => brand.id == product.brandId);

  ProductModel? productById(String id) {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  List<ProductModel> productsByBrand(String brandId) =>
      products.where((product) => product.brandId == brandId).toList();

  List<ProductModel> productsByCategory(String categoryId) => products
      .where((product) => product.categoryIds.contains(categoryId))
      .toList();

  /// Brands that have at least one product in the category.
  List<BrandModel> brandsInCategory(String categoryId) {
    final ids = productsByCategory(
      categoryId,
    ).map((product) => product.brandId).toSet();
    return brands.where((brand) => ids.contains(brand.id)).toList();
  }

  List<ProductModel> search(String query) {
    final text = query.trim().toLowerCase();
    if (text.isEmpty) return const [];
    return products.where((product) {
      final brandName = brandOf(product).name.toLowerCase();
      return product.title.toLowerCase().contains(text) ||
          brandName.contains(text);
    }).toList();
  }
}
