import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/coupon_model.dart';
import 'package:yas_martix/core/data/repositories/admin/crud_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

typedef CouponFormArgs = ({CouponModel? item, List<CouponModel> existing});

class CouponFormState {
  final bool isSaving;
  final String errorMessage;
  final CouponModel? saved;

  const CouponFormState({
    this.isSaving = false,
    this.errorMessage = "",
    this.saved,
  });
}

/// Create or edit a promo code. The code can't change after it is made:
/// orders keep it, and the table counts its uses by it.
class CouponFormCubit extends Cubit<CouponFormState> {
  final CrudRepository<CouponModel> _repository;
  final CouponModel? original;
  final List<CouponModel> existing;

  CouponFormCubit({
    required CrudRepository<CouponModel> repository,
    required this.existing,
    this.original,
  }) : _repository = repository,
       super(const CouponFormState());

  bool get isEditing => original != null;

  String? validateCode(String? value) {
    final code = CouponModel.normalize(value ?? "");
    if (!RegExp(r"^[A-Z0-9_-]{3,20}$").hasMatch(code)) {
      return "3-20 letters, digits, - or _.";
    }
    final taken = existing.any(
      (c) => c.code == code && c.code != original?.code,
    );
    return taken ? "This code already exists." : null;
  }

  static String? validateValue(String? value, CouponType type) {
    final number = double.tryParse(value?.trim() ?? "");
    if (number == null || number <= 0) return "Enter a number above 0.";
    if (type == CouponType.percent && number > 90) return "At most 90%.";
    return null;
  }

  static String? validateMinimum(String? value) {
    final text = value?.trim() ?? "";
    if (text.isEmpty) return null;
    final number = double.tryParse(text);
    return number == null || number < 0 ? "Enter 0 or more." : null;
  }

  Future<void> save({
    required String code,
    required CouponType type,
    required String value,
    required String minimumOrder,
    required bool active,
    DateTime? expiresAt,
  }) async {
    final problem =
        (isEditing ? null : validateCode(code)) ??
        validateValue(value, type) ??
        validateMinimum(minimumOrder);
    if (problem != null) {
      emit(CouponFormState(errorMessage: problem));
      return;
    }
    emit(const CouponFormState(isSaving: true));
    final item = CouponModel(
      code: original?.code ?? CouponModel.normalize(code),
      type: type,
      value: double.parse(value.trim()),
      minimumOrder: double.tryParse(minimumOrder.trim()) ?? 0,
      active: active,
      // The whole last day counts.
      expiresAt: expiresAt == null
          ? null
          : DateTime(
              expiresAt.year,
              expiresAt.month,
              expiresAt.day,
              23,
              59,
              59,
            ),
      createdAt: original?.createdAt,
    );
    try {
      if (isEditing) {
        await _repository.update(item.code, item);
        emit(CouponFormState(saved: item));
      } else {
        emit(CouponFormState(saved: await _repository.create(item)));
      }
    } catch (error) {
      emit(CouponFormState(errorMessage: AppException.from(error).message));
    }
  }
}
