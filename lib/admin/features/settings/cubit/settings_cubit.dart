import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/media_model.dart';
import 'package:yas_martix/core/data/models/user_model.dart';
import 'package:yas_martix/core/data/repositories/media/media_repository.dart';
import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/core/data/repositories/settings/settings_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

class SettingsState {
  final StoreSettings settings;
  final bool isLoading;
  final bool isSaving;
  final bool isUploading;
  final bool saved;
  final String errorMessage;

  const SettingsState({
    this.settings = const StoreSettings(),
    this.isLoading = true,
    this.isSaving = false,
    this.isUploading = false,
    this.saved = false,
    this.errorMessage = "",
  });
}

/// The store's settings (course video 113: app name, tax, shipping and
/// free shipping over an amount). Unlike the course, the app really uses
/// them at checkout.
class SettingsCubit extends Cubit<SettingsState> {
  final SettingsRepository _repository;
  final MediaRepository? _media;

  /// One for the whole panel: the sidebar shows the logo and name, the
  /// Settings page edits them (course video 113).
  SettingsCubit({
    required SettingsRepository repository,
    MediaRepository? mediaRepository,
  }) : _repository = repository,
       _media = mediaRepository,
       super(const SettingsState());

  bool get canUpload => _media?.canUpload ?? false;

  /// Uploads a new logo (Media library, App folder) and saves its link at
  /// once, as in the course.
  Future<void> uploadLogo(String name, Uint8List bytes) async {
    final media = _media;
    if (media == null) return;
    final settings = state.settings;
    emit(
      SettingsState(settings: settings, isLoading: false, isUploading: true),
    );
    try {
      final item = await media.upload(
        bytes: bytes,
        name: name,
        folder: MediaFolder.app,
      );
      if (!UserModel.isPictureUrl(item.url)) {
        throw const AppException("The logo link was not accepted.");
      }
      final updated = settings.copyWith(logo: item.url);
      await _repository.save(updated);
      emit(SettingsState(settings: updated, isLoading: false, saved: true));
    } catch (error) {
      emit(
        SettingsState(
          settings: settings,
          isLoading: false,
          errorMessage: AppException.from(error).message,
        ),
      );
    }
  }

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
      logo: state.settings.logo,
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
