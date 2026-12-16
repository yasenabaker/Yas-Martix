import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/data/repositories/admin/crud_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// What the table passes to the form: the category to edit (null to
/// create) and every category, to check names and parents.
typedef CategoryFormArgs = ({
  CategoryModel? item,
  List<CategoryModel> existing,
});

class CategoryFormState {
  final bool isSaving;
  final String errorMessage;

  /// The saved category, once the save succeeded.
  final CategoryModel? saved;

  const CategoryFormState({
    this.isSaving = false,
    this.errorMessage = "",
    this.saved,
  });
}

/// Create or edit one category (course video 96).
class CategoryFormCubit extends Cubit<CategoryFormState> {
  final CrudRepository<CategoryModel> _repository;

  /// The category being edited; null when creating.
  final CategoryModel? original;

  /// Every category, to check the name and the parent.
  final List<CategoryModel> existing;

  CategoryFormCubit({
    required CrudRepository<CategoryModel> repository,
    required this.existing,
    this.original,
  }) : _repository = repository,
       super(const CategoryFormState());

  bool get isEditing => original != null;

  /// Field-level check for the name; null when valid.
  String? validateName(String? value) {
    final name = value?.trim() ?? "";
    if (name.isEmpty) return "Category name is required.";
    if (name.length > 50) return "Use at most 50 characters.";
    final taken = existing.any(
      (c) => c.id != original?.id && c.name.toLowerCase() == name.toLowerCase(),
    );
    return taken ? "A category with this name already exists." : null;
  }

  /// Parents the category may have: not itself and not one of its own
  /// sub-categories (that would make a loop).
  List<CategoryModel> get parentOptions {
    final self = original?.id;
    if (self == null) return existing;
    final descendants = <String>{self};
    var grew = true;
    while (grew) {
      grew = false;
      for (final c in existing) {
        if (descendants.contains(c.parentId) && descendants.add(c.id)) {
          grew = true;
        }
      }
    }
    return existing.where((c) => !descendants.contains(c.id)).toList();
  }

  Future<void> save({
    required String name,
    required String image,
    required String banner,
    required String parentId,
    required bool isFeatured,
  }) async {
    if (validateName(name) != null) return;
    if (image.isEmpty) {
      emit(const CategoryFormState(errorMessage: "Choose an image."));
      return;
    }
    emit(const CategoryFormState(isSaving: true));
    final item = CategoryModel(
      id: original?.id ?? "",
      name: name.trim(),
      image: image,
      banner: banner,
      parentId: parentId,
      isFeatured: isFeatured,
      createdAt: original?.createdAt,
    );
    try {
      if (isEditing) {
        await _repository.update(item.id, item);
        emit(CategoryFormState(saved: item));
      } else {
        emit(CategoryFormState(saved: await _repository.create(item)));
      }
    } catch (error) {
      emit(CategoryFormState(errorMessage: AppException.from(error).message));
    }
  }
}
