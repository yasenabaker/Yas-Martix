import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/models/review_model.dart';
import 'package:yas_martix/core/data/repositories/shop_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

part 'catalog_state.dart';

class CatalogCubit extends Cubit<CatalogState> {
  final ShopRepository _repository;

  CatalogCubit(this._repository) : super(CatalogInitial());

  Future<void> loadCatalog() async {
    emit(CatalogLoading());
    try {
      final data = await _repository.fetchCatalog();
      emit(CatalogLoaded(data));
    } catch (error) {
      emit(CatalogError(AppException.from(error).message));
    }
  }

  /// Safe lookup for widgets: null until the catalogue has loaded.
  BrandModel? brandOf(ProductModel product) {
    final current = state;
    return current is CatalogLoaded ? current.brandOf(product) : null;
  }
}
