import 'package:yas_martix/admin/core/list/base_list_cubit.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/repositories/admin/crud_repository.dart';

/// The products table (course videos 100-104): product, stock, sold,
/// brand, price, date.
class ProductsCubit extends BaseListCubit<ProductModel> {
  final CrudRepository<ProductModel> _repository;
  final CrudRepository<BrandModel> _brands;
  final CrudRepository<CategoryModel> _categories;

  /// Loaded with the products, for brand names and the form.
  List<BrandModel> brands = const [];
  List<CategoryModel> categories = const [];

  ProductsCubit({
    required CrudRepository<ProductModel> repository,
    required CrudRepository<BrandModel> brandRepository,
    required CrudRepository<CategoryModel> categoryRepository,
  }) : _repository = repository,
       _brands = brandRepository,
       _categories = categoryRepository;

  static const int productColumn = 0;
  static const int stockColumn = 1;
  static const int soldColumn = 2;
  static const int priceColumn = 4;
  static const int dateColumn = 5;

  @override
  Future<List<ProductModel>> fetchItems() async {
    final (products, brands, categories) = await (
      _repository.fetchAll(),
      _brands.fetchAll(),
      _categories.fetchAll(),
    ).wait;
    this.brands = brands;
    this.categories = categories;
    return products;
  }

  @override
  Future<void> deleteItem(ProductModel item) => _repository.delete(item.id);

  @override
  String idOf(ProductModel item) => item.id;

  /// Matches the title or the brand name.
  @override
  bool containsSearchQuery(ProductModel item, String query) =>
      item.title.toLowerCase().contains(query) ||
      brandName(item).toLowerCase().contains(query);

  @override
  Comparable<dynamic>? sortValue(ProductModel item, int column) =>
      switch (column) {
        productColumn => item.title.toLowerCase(),
        stockColumn => item.stock,
        soldColumn => item.soldQuantity,
        priceColumn => priceRange(item).$1,
        dateColumn => item.createdAt ?? DateTime(2000),
        _ => null,
      };

  String brandName(ProductModel item) {
    for (final b in brands) {
      if (b.id == item.brandId) return b.name;
    }
    return "";
  }

  BrandModel? brandOf(ProductModel item) {
    for (final b in brands) {
      if (b.id == item.brandId) return b;
    }
    return null;
  }

  /// Lowest and highest price the customer pays (variations may differ).
  static (double, double) priceRange(ProductModel item) {
    final prices = item.isVariable
        ? [for (final v in item.variations) item.finalPriceFor(v.color, v.size)]
        : [item.finalPrice];
    prices.sort();
    return (prices.first, prices.last);
  }
}
