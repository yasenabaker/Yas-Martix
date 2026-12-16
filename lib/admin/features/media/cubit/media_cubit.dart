import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/media_model.dart';
import 'package:yas_martix/core/data/repositories/media/media_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// A file chosen for upload.
typedef PickedImage = ({String name, Uint8List bytes});

class MediaState {
  final List<MediaModel> items;
  final MediaFolder? folder;
  final bool isLoading;

  /// Files still being sent.
  final int uploading;
  final String errorMessage;

  /// "3 pictures uploaded" after an upload; empty otherwise.
  final String doneMessage;

  const MediaState({
    this.items = const [],
    this.folder,
    this.isLoading = true,
    this.uploading = 0,
    this.errorMessage = "",
    this.doneMessage = "",
  });

  List<MediaModel> get visible =>
      folder == null ? items : items.where((m) => m.folder == folder).toList();

  int countOf(MediaFolder f) => items.where((m) => m.folder == f).length;

  MediaState copyWith({
    List<MediaModel>? items,
    MediaFolder? Function()? folder,
    bool? isLoading,
    int? uploading,
    String? errorMessage,
    String? doneMessage,
  }) => MediaState(
    items: items ?? this.items,
    folder: folder == null ? this.folder : folder(),
    isLoading: isLoading ?? this.isLoading,
    uploading: uploading ?? this.uploading,
    errorMessage: errorMessage ?? "",
    doneMessage: doneMessage ?? "",
  );
}

/// The Media page (course videos 92-96): folders, upload, details.
class MediaCubit extends Cubit<MediaState> {
  final MediaRepository _repository;

  MediaCubit({required MediaRepository repository})
    : _repository = repository,
      super(const MediaState());

  bool get canUpload => _repository.canUpload;

  Future<void> load() async {
    try {
      emit(
        state.copyWith(items: await _repository.fetchAll(), isLoading: false),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: AppException.from(error).message,
        ),
      );
    }
  }

  void showFolder(MediaFolder? folder) =>
      emit(state.copyWith(folder: () => folder));

  /// Uploads into [folder]; files that fail are reported, the rest go on.
  Future<void> upload(List<PickedImage> files, MediaFolder folder) async {
    if (files.isEmpty) return;
    emit(state.copyWith(uploading: files.length));
    final added = <MediaModel>[];
    final problems = <String>[];
    for (final file in files) {
      try {
        added.add(
          await _repository.upload(
            bytes: file.bytes,
            name: file.name,
            folder: folder,
          ),
        );
      } catch (error) {
        problems.add(AppException.from(error).message);
      }
      emit(state.copyWith(uploading: state.uploading - 1));
    }
    emit(
      state.copyWith(
        items: [...added, ...state.items],
        uploading: 0,
        errorMessage: problems.join("\n"),
        doneMessage: added.isEmpty
            ? ""
            : "${added.length} ${added.length == 1 ? "picture" : "pictures"} uploaded",
      ),
    );
  }

  Future<void> remove(MediaModel item) async {
    try {
      await _repository.remove(item);
      emit(state.copyWith(items: [...state.items]..remove(item)));
    } catch (error) {
      emit(state.copyWith(errorMessage: AppException.from(error).message));
    }
  }
}
