import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/data/models/media_model.dart';
import 'package:yas_martix/core/data/repositories/media/media_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// A file chosen for upload.
typedef PickedImage = ({String name, Uint8List bytes});

/// The pictures of one folder read so far.
class FolderPage {
  final List<MediaModel> items;
  final bool hasMore;
  final bool isLoading;

  /// True once the first page was read. A folder can hold just-uploaded
  /// pictures before that.
  final bool loaded;

  const FolderPage({
    this.items = const [],
    this.hasMore = true,
    this.isLoading = false,
    this.loaded = false,
  });

  FolderPage copyWith({
    List<MediaModel>? items,
    bool? hasMore,
    bool? isLoading,
    bool? loaded,
  }) => FolderPage(
    items: items ?? this.items,
    hasMore: hasMore ?? this.hasMore,
    isLoading: isLoading ?? this.isLoading,
    loaded: loaded ?? this.loaded,
  );
}

class MediaState {
  /// The folder shown on the Media page; null until one is chosen.
  final MediaFolder? folder;
  final Map<MediaFolder, FolderPage> pages;

  /// Files picked or dropped, waiting for "Upload".
  final List<PickedImage> pending;
  final MediaFolder? uploadFolder;
  final bool isUploading;
  final String errorMessage;

  /// "3 pictures uploaded" after an upload; empty otherwise.
  final String doneMessage;

  const MediaState({
    this.folder,
    this.pages = const {},
    this.pending = const [],
    this.uploadFolder,
    this.isUploading = false,
    this.errorMessage = "",
    this.doneMessage = "",
  });

  FolderPage pageOf(MediaFolder folder) => pages[folder] ?? const FolderPage();

  MediaState copyWith({
    MediaFolder? Function()? folder,
    Map<MediaFolder, FolderPage>? pages,
    List<PickedImage>? pending,
    MediaFolder? Function()? uploadFolder,
    bool? isUploading,
    String? errorMessage,
    String? doneMessage,
  }) => MediaState(
    folder: folder == null ? this.folder : folder(),
    pages: pages ?? this.pages,
    pending: pending ?? this.pending,
    uploadFolder: uploadFolder == null ? this.uploadFolder : uploadFolder(),
    isUploading: isUploading ?? this.isUploading,
    errorMessage: errorMessage ?? "",
    doneMessage: doneMessage ?? "",
  );
}

/// The Media library (course videos 92-96), shared by the Media page and
/// every picture picker of the panel: a folder is read 20 pictures at a
/// time ("Load More"), and what was read stays here, so opening a picker
/// again costs no Firestore reads.
class MediaCubit extends Cubit<MediaState> {
  final MediaRepository _repository;

  MediaCubit({required MediaRepository repository})
    : _repository = repository,
      super(const MediaState());

  bool get canUpload => _repository.canUpload;

  /// Shows [folder]; reads its first page the first time only.
  Future<void> showFolder(MediaFolder? folder) async {
    emit(state.copyWith(folder: () => folder));
    if (folder != null && !state.pageOf(folder).loaded) {
      await loadMore(folder);
    }
  }

  /// Reads the next 20 pictures of [folder].
  Future<void> loadMore(MediaFolder folder) async {
    final page = state.pageOf(folder);
    if (page.isLoading || !page.hasMore) return;
    _setPage(folder, page.copyWith(isLoading: true));
    try {
      final next = await _repository.fetchPage(
        folder,
        afterId: page.loaded && page.items.isNotEmpty
            ? page.items.last.id
            : null,
      );
      // Pictures uploaded before the first read come back in it.
      final known = {for (final m in page.items) m.id};
      _setPage(
        folder,
        FolderPage(
          items: [...page.items, ...next.where((m) => !known.contains(m.id))],
          hasMore: next.length == MediaRepository.pageSize,
          loaded: true,
        ),
      );
    } catch (error) {
      _setPage(folder, page.copyWith(isLoading: false));
      emit(state.copyWith(errorMessage: AppException.from(error).message));
    }
  }

  void _setPage(MediaFolder folder, FolderPage page) =>
      emit(state.copyWith(pages: {...state.pages, folder: page}));

  /// Adds picked or dropped files; ones that can't be sent are reported.
  void addPending(List<PickedImage> files) {
    final ok = <PickedImage>[];
    final problems = <String>[];
    for (final f in files) {
      final problem = MediaRepository.problemWith(f.name, f.bytes.length);
      problem == null ? ok.add(f) : problems.add(problem);
    }
    emit(
      state.copyWith(
        pending: [...state.pending, ...ok],
        errorMessage: problems.join("\n"),
      ),
    );
  }

  void removePending(int index) =>
      emit(state.copyWith(pending: [...state.pending]..removeAt(index)));

  void clearPending() => emit(state.copyWith(pending: const []));

  void setUploadFolder(MediaFolder? folder) =>
      emit(state.copyWith(uploadFolder: () => folder));

  /// Uploads the pending files into the chosen folder; a file that fails
  /// is reported and the rest go on. Returns what was uploaded.
  Future<List<MediaModel>> upload() async {
    final folder = state.uploadFolder;
    if (folder == null) {
      emit(state.copyWith(errorMessage: "Select the folder to upload into."));
      return const [];
    }
    if (state.pending.isEmpty) return const [];
    emit(state.copyWith(isUploading: true));
    final added = <MediaModel>[];
    final failed = <PickedImage>[];
    final problems = <String>[];
    for (final file in state.pending) {
      try {
        added.add(
          await _repository.upload(
            bytes: file.bytes,
            name: file.name,
            folder: folder,
          ),
        );
      } catch (error) {
        failed.add(file);
        problems.add(AppException.from(error).message);
      }
    }
    final page = state.pageOf(folder);
    emit(
      state.copyWith(
        pages: {
          ...state.pages,
          folder: page.copyWith(items: [...added, ...page.items]),
        },
        pending: failed,
        isUploading: false,
        errorMessage: problems.join("\n"),
        doneMessage: added.isEmpty
            ? ""
            : "${added.length} ${added.length == 1 ? "picture" : "pictures"} uploaded",
      ),
    );
    return added;
  }

  Future<void> remove(MediaModel item) async {
    try {
      await _repository.remove(item);
      final page = state.pageOf(item.folder);
      _setPage(
        item.folder,
        page.copyWith(
          items: [...page.items]..removeWhere((m) => m.id == item.id),
        ),
      );
    } catch (error) {
      emit(state.copyWith(errorMessage: AppException.from(error).message));
    }
  }
}
