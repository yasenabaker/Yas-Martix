import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/banner_model.dart';
import 'package:yas_martix/core/data/repositories/admin/crud_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

typedef BannerFormArgs = ({BannerModel? item, Map<String, String> targets});

class BannerFormState {
  final bool isSaving;
  final String errorMessage;
  final BannerModel? saved;

  const BannerFormState({
    this.isSaving = false,
    this.errorMessage = "",
    this.saved,
  });
}

/// Create or edit a banner (course video 111).
class BannerFormCubit extends Cubit<BannerFormState> {
  final CrudRepository<BannerModel> _repository;
  final BannerModel? original;
  final Map<String, String> targets;

  BannerFormCubit({
    required CrudRepository<BannerModel> repository,
    required this.targets,
    this.original,
  }) : _repository = repository,
       super(const BannerFormState());

  bool get isEditing => original != null;

  Future<void> save({
    required String image,
    required String target,
    required bool active,
  }) async {
    if (image.isEmpty) {
      emit(const BannerFormState(errorMessage: "Choose an image."));
      return;
    }
    if (!targets.containsKey(target)) {
      emit(const BannerFormState(errorMessage: "Choose where it leads."));
      return;
    }
    emit(const BannerFormState(isSaving: true));
    final item = BannerModel(
      id: original?.id ?? "",
      image: image,
      target: target,
      active: active,
      createdAt: original?.createdAt,
    );
    try {
      if (isEditing) {
        await _repository.update(item.id, item);
        emit(BannerFormState(saved: item));
      } else {
        emit(BannerFormState(saved: await _repository.create(item)));
      }
    } catch (error) {
      emit(BannerFormState(errorMessage: AppException.from(error).message));
    }
  }
}
