import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/store_page.dart';
import 'package:yas_martix/core/data/repositories/pages/store_pages_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

class StorePagesState {
  final List<StorePage> pages;
  final bool isLoading;
  final bool isSaving;
  final StorePage? saved;
  final String errorMessage;

  const StorePagesState({
    this.pages = const [],
    this.isLoading = true,
    this.isSaving = false,
    this.saved,
    this.errorMessage = "",
  });

  StorePagesState copyWith({
    List<StorePage>? pages,
    bool? isLoading,
    bool? isSaving,
    StorePage? saved,
    String? errorMessage,
  }) => StorePagesState(
    pages: pages ?? this.pages,
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    saved: saved,
    errorMessage: errorMessage ?? "",
  );
}

/// The store's text pages, shown in the app's Help & Legal section.
class StorePagesCubit extends Cubit<StorePagesState> {
  final StorePagesRepository _repository;

  StorePagesCubit({required StorePagesRepository repository})
    : _repository = repository,
      super(const StorePagesState());

  Future<void> load() async {
    try {
      final pages = await Future.wait(StorePage.ids.map(_repository.fetch));
      emit(StorePagesState(pages: pages, isLoading: false));
    } catch (error) {
      emit(
        StorePagesState(
          isLoading: false,
          errorMessage: AppException.from(error).message,
        ),
      );
    }
  }

  static String? validateTitle(String? v) {
    final t = v?.trim() ?? "";
    if (t.isEmpty) return "Enter the page title.";
    return t.length > StorePage.maxTitle
        ? "Use at most ${StorePage.maxTitle} characters."
        : null;
  }

  static String? validateBody(String? v) {
    final t = v?.trim() ?? "";
    if (t.length < 20) return "Write the page (at least 20 characters).";
    return t.length > StorePage.maxBody
        ? "Use at most ${StorePage.maxBody} characters."
        : null;
  }

  Future<void> save(
    String id, {
    required String title,
    required String body,
  }) async {
    final problem = validateTitle(title) ?? validateBody(body);
    if (problem != null) {
      emit(state.copyWith(errorMessage: problem));
      return;
    }
    final page = StorePage(id: id, title: title.trim(), body: body.trim());
    emit(state.copyWith(isSaving: true));
    try {
      await _repository.save(page);
      emit(
        state.copyWith(
          isSaving: false,
          saved: page,
          pages: [
            for (final p in state.pages)
              if (p.id == id) page else p,
          ],
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isSaving: false,
          errorMessage: AppException.from(error).message,
        ),
      );
    }
  }
}
