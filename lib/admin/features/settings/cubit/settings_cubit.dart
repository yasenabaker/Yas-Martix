import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/core/data/repositories/settings/settings_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

class SettingsState {
  final StoreSettings settings;
  final bool isLoading;
  final bool isSaving;
  final bool saved;
  final String errorMessage;

  const SettingsState({
    this.settings = const StoreSettings(),
    this.isLoading = true,
    this.isSaving = false,
    this.saved = false,
    this.errorMessage = "",
  });
}

/// The store's settings (course video 113: app name, tax, shipping and
/// free shipping over an amount). Unlike the course, the app really uses
/// them at checkout.
class SettingsCubit extends Cubit<SettingsState> {
  final SettingsRepository _repository;

  SettingsCubit({required SettingsRepository repository})
    : _repository = repository,
      super(const SettingsState());

  Future<void> load() async {
    try {
      emit(
        SettingsState(settings: await _repository.fetch(), isLoading: false),
      );
    } catch (error) {
      emit(
        SettingsState(
          isLoading: false,
          errorMessage: AppException.from(error).message,
        ),
      );
    }
  }

  static String? validateName(String? v) {
    final name = v?.trim() ?? "";
    if (name.isEmpty) return "Enter the store name.";
    return name.length > 40 ? "Use at most 40 characters." : null;
  }

  static String? validateRate(String? v) {
    final rate = double.tryParse(v?.trim() ?? "");
    if (rate == null || rate < 0 || rate > 30) return "Enter 0 to 30.";
    return null;
  }

  static String? validateMoney(String? v) {
    final value = double.tryParse(v?.trim() ?? "");
    if (value == null || value < 0 || value > 10000) return "Enter 0 or more.";
    return null;
  }

  Future<void> save({
    required String storeName,
    required String taxRate,
    required String shippingFee,
    required String freeShippingOver,
  }) async {
    final problem =
        validateName(storeName) ??
        validateRate(taxRate) ??
        validateMoney(shippingFee) ??
        validateMoney(freeShippingOver);
    if (problem != null) {
      emit(
        SettingsState(
          settings: state.settings,
          isLoading: false,
          errorMessage: problem,
        ),
      );
      return;
    }
    final settings = StoreSettings(
      storeName: storeName.trim(),
      taxRate: double.parse(taxRate.trim()),
      shippingFee: double.parse(shippingFee.trim()),
      freeShippingOver: double.parse(freeShippingOver.trim()),
    );
    emit(
      SettingsState(settings: state.settings, isLoading: false, isSaving: true),
    );
    try {
      await _repository.save(settings);
      emit(SettingsState(settings: settings, isLoading: false, saved: true));
    } catch (error) {
      emit(
        SettingsState(
          settings: state.settings,
          isLoading: false,
          errorMessage: AppException.from(error).message,
        ),
      );
    }
  }
}
