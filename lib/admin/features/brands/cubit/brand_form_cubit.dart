import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/repositories/admin/crud_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// What the table passes to the form.
typedef BrandFormArgs = ({
  BrandModel? item,
  List<BrandModel> existing,
  List<CategoryModel> categories,
});

class BrandFormState {
  final bool isSaving;
  final String errorMessage;
  final BrandModel? saved;

  const BrandFormState({
    this.isSaving = false,
    this.errorMessage = "",
    this.saved,
  });
}

/// Create or edit one brand (course video 99).
class BrandFormCubit extends Cubit<BrandFormState> {
  final CrudRepository<BrandModel> _repository;
  final BrandModel? original;
  final List<BrandModel> existing;
  final List<CategoryModel> categories;

  BrandFormCubit({
    required CrudRepository<BrandModel> repository,
    required this.existing,
    required this.categories,
    this.original,
  }) : _repository = repository,
       super(const BrandFormState());

  bool get isEditing => original != null;

  String? validateName(String? value) {
    final name = value?.trim() ?? "";
    if (name.isEmpty) return "Brand name is required.";
    if (name.length > 50) return "Use at most 50 characters.";
    final taken = existing.any(
      (b) => b.id != original?.id && b.name.toLowerCase() == name.toLowerCase(),
    );
    return taken ? "A brand with this name already exists." : null;
  }

  Future<void> save({
    required String name,
    required String image,
    required Set<String> categoryIds,
    required bool isFeatured,
  }) async {
    if (validateName(name) != null) return;
    if (image.isEmpty) {
      emit(const BrandFormState(errorMessage: "Choose an image."));
      return;
    }
    emit(const BrandFormState(isSaving: true));
    // Keep the categories in the catalogue's order; drop deleted ones.
    final ids = [
      for (final c in categories)
        if (categoryIds.contains(c.id)) c.id,
    ];
    final item = BrandModel(
      id: original?.id ?? "",
      name: name.trim(),
      image: image,
      isFeatured: isFeatured,
      categoryIds: ids,
      createdAt: original?.createdAt,
    );
    try {
      if (isEditing) {
        await _repository.update(item.id, item);
        emit(BrandFormState(saved: item));
      } else {
        emit(BrandFormState(saved: await _repository.create(item)));
      }
    } catch (error) {
      emit(BrandFormState(errorMessage: AppException.from(error).message));
    }
  }
}
