import 'package:yas_martix/admin/core/list/base_list_cubit.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';
import 'package:yas_martix/core/data/repositories/admin/crud_repository.dart';

/// The brands table (course videos 98-99).
class BrandsCubit extends BaseListCubit<BrandModel> {
  final CrudRepository<BrandModel> _repository;
  final CrudRepository<CategoryModel> _categories;
  final AdminRepository _admin;

  /// Loaded with the brands, to show category names and fill the form.
  List<CategoryModel> categories = const [];

  BrandsCubit({
    required CrudRepository<BrandModel> repository,
    required CrudRepository<CategoryModel> categoryRepository,
    required AdminRepository adminRepository,
  }) : _repository = repository,
       _categories = categoryRepository,
       _admin = adminRepository;

  static const int nameColumn = 0;
  static const int dateColumn = 3;

  @override
  Future<List<BrandModel>> fetchItems() async {
    final (brands, categories) = await (
      _repository.fetchAll(),
      _categories.fetchAll(),
    ).wait;
    this.categories = categories;
    return brands;
  }

  @override
  Future<void> deleteItem(BrandModel item) => _repository.delete(item.id);

  @override
  String idOf(BrandModel item) => item.id;

  /// Matches the brand's name or one of its categories.
  @override
  bool containsSearchQuery(BrandModel item, String query) =>
      item.name.toLowerCase().contains(query) ||
      categoryNames(item).any((name) => name.toLowerCase().contains(query));

  @override
  Comparable<dynamic>? sortValue(BrandModel item, int column) =>
      switch (column) {
        nameColumn => item.name.toLowerCase(),
        dateColumn => item.createdAt ?? DateTime(2000),
        _ => null,
      };

  List<String> categoryNames(BrandModel item) => [
    for (final c in categories)
      if (item.categoryIds.contains(c.id)) c.name,
  ];

  /// The course deletes a brand even when products still use it.
  @override
  Future<String?> deleteBlockedReason(BrandModel item) async {
    final products = await _admin.countProductsOfBrand(item.id);
    if (products == 0) return null;
    return '"${item.name}" is used by $products '
        "${products == 1 ? "product" : "products"}. "
        "Change their brand first.";
  }
}
