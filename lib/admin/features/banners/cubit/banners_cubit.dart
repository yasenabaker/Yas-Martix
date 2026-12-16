import 'package:yas_martix/admin/core/list/base_list_cubit.dart';
import 'package:yas_martix/core/data/models/banner_model.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/repositories/admin/crud_repository.dart';

/// The banners table (course videos 110-111): picture, where it leads,
/// active, date.
class BannersCubit extends BaseListCubit<BannerModel> {
  final CrudRepository<BannerModel> _repository;
  final CrudRepository<BrandModel> _brands;
  final CrudRepository<CategoryModel> _categories;

  List<BrandModel> brands = const [];
  List<CategoryModel> categories = const [];

  BannersCubit({
    required CrudRepository<BannerModel> repository,
    required CrudRepository<BrandModel> brandRepository,
    required CrudRepository<CategoryModel> categoryRepository,
  }) : _repository = repository,
       _brands = brandRepository,
       _categories = categoryRepository;

  static const int dateColumn = 3;

  @override
  Future<List<BannerModel>> fetchItems() async {
    final (banners, brands, categories) = await (
      _repository.fetchAll(),
      _brands.fetchAll(),
      _categories.fetchAll(),
    ).wait;
    this.brands = brands;
    this.categories = categories;
    return banners;
  }

  @override
  Future<void> deleteItem(BannerModel item) => _repository.delete(item.id);

  @override
  String idOf(BannerModel item) => item.id;

  @override
  bool containsSearchQuery(BannerModel item, String query) =>
      targetLabel(item.target).toLowerCase().contains(query);

  @override
  Comparable<dynamic>? sortValue(BannerModel item, int column) =>
      column == dateColumn ? item.createdAt ?? DateTime(2000) : null;

  /// Every place a banner can lead, with a readable name.
  Map<String, String> get targets => targetsFor(brands, categories);

  static Map<String, String> targetsFor(
    List<BrandModel> brands,
    List<CategoryModel> categories,
  ) => {
    ...BannerTargets.fixed,
    for (final b in brands) "brand:${b.id}": "Brand: ${b.name}",
    for (final c in categories) "category:${c.id}": "Category: ${c.name}",
  };

  /// A link to a deleted brand or category says so.
  String targetLabel(String target) => targets[target] ?? "Removed ($target)";
}
