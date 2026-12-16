import 'package:yas_martix/admin/core/list/base_list_cubit.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';
import 'package:yas_martix/core/data/repositories/admin/crud_repository.dart';

/// The categories table: only what is specific to categories.
class CategoriesCubit extends BaseListCubit<CategoryModel> {
  final CrudRepository<CategoryModel> _repository;
  final AdminRepository _admin;

  CategoriesCubit({
    required CrudRepository<CategoryModel> repository,
    required AdminRepository adminRepository,
  }) : _repository = repository,
       _admin = adminRepository;

  /// Columns: 0 name, 3 date.
  static const int nameColumn = 0;
  static const int dateColumn = 3;

  @override
  Future<List<CategoryModel>> fetchItems() => _repository.fetchAll();

  @override
  Future<void> deleteItem(CategoryModel item) => _repository.delete(item.id);

  @override
  String idOf(CategoryModel item) => item.id;

  @override
  bool containsSearchQuery(CategoryModel item, String query) =>
      item.name.toLowerCase().contains(query);

  @override
  Comparable<dynamic>? sortValue(CategoryModel item, int column) =>
      switch (column) {
        nameColumn => item.name.toLowerCase(),
        dateColumn => item.createdAt ?? DateTime(2000),
        _ => null,
      };

  String parentName(CategoryModel item) {
    for (final c in state.all) {
      if (c.id == item.parentId) return c.name;
    }
    return "";
  }

  /// The course deletes a category even when products still use it,
  /// which leaves those products without a category.
  @override
  Future<String?> deleteBlockedReason(CategoryModel item) async {
    final children = state.all.where((c) => c.parentId == item.id);
    if (children.isNotEmpty) {
      return '"${item.name}" has sub-categories (${children.first.name}). '
          "Move or delete them first.";
    }
    final products = await _admin.countProductsInCategory(item.id);
    if (products > 0) {
      return '"${item.name}" is used by $products '
          "${products == 1 ? "product" : "products"}. "
          "Move them to another category first.";
    }
    return null;
  }
}
