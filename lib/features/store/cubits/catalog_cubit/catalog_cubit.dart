import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/data/models/review_model.dart';
import 'package:yas_martix/core/data/repositories/shop_repository.dart';

part 'catalog_state.dart';

class CatalogCubit extends Cubit<CatalogState> {
  final ShopRepository _repository;

  CatalogCubit(this._repository) : super(CatalogInitial());

  Future<void> loadCatalog() async {
    emit(CatalogLoading());
    try {
      final data = await _repository.fetchCatalog();
      emit(CatalogLoaded(data));
    } catch (e) {
      emit(CatalogError("Could not load the store. Please try again."));
    }
  }
}
