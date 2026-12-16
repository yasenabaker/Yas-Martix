import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// Everything an admin table shows: the items after search and sort,
/// and which rows are ticked.
class ListState<T> {
  final List<T> all;
  final List<T> visible;
  final String query;
  final int? sortColumn;
  final bool ascending;
  final Set<String> selectedIds;
  final bool isLoading;
  final bool isDeleting;
  final String errorMessage;

  const ListState({
    this.all = const [],
    this.visible = const [],
    this.query = "",
    this.sortColumn,
    this.ascending = true,
    this.selectedIds = const {},
    this.isLoading = true,
    this.isDeleting = false,
    this.errorMessage = "",
  });

  ListState<T> copyWith({
    List<T>? all,
    List<T>? visible,
    String? query,
    int? sortColumn,
    bool? ascending,
    Set<String>? selectedIds,
    bool? isLoading,
    bool? isDeleting,
    String? errorMessage,
  }) {
    return ListState<T>(
      all: all ?? this.all,
      visible: visible ?? this.visible,
      query: query ?? this.query,
      sortColumn: sortColumn ?? this.sortColumn,
      ascending: ascending ?? this.ascending,
      selectedIds: selectedIds ?? this.selectedIds,
      isLoading: isLoading ?? this.isLoading,
      isDeleting: isDeleting ?? this.isDeleting,
      errorMessage: errorMessage ?? "",
    );
  }
}

/// The course's reusable controller (video 97) as a Cubit: loading,
/// search, sort, selection and delete are written once here. A page's
/// cubit only says how to fetch, delete, search and sort its items
/// (about 25 lines instead of 200).
abstract class BaseListCubit<T> extends Cubit<ListState<T>> {
  BaseListCubit() : super(ListState<T>());

  Future<List<T>> fetchItems();
  Future<void> deleteItem(T item);
  String idOf(T item);
  bool containsSearchQuery(T item, String query);

  /// The value a table column sorts by; null when the column does not sort.
  Comparable<dynamic>? sortValue(T item, int column) => null;

  /// Fails with a readable reason when [item] must not be deleted
  /// (e.g. a category that still has products). Null means it may.
  Future<String?> deleteBlockedReason(T item) async => null;

  /// Extra filter besides the search (e.g. one order status).
  bool matchesFilter(T item) => true;

  /// Applies the filter again after it changed.
  void refilter() => emit(_derive(state));

  Future<void> load() async {
    emit(state.copyWith(isLoading: true));
    try {
      final items = await fetchItems();
      emit(_derive(state.copyWith(all: items, isLoading: false)));
    } catch (error) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: AppException.from(error).message,
        ),
      );
    }
  }

  void search(String query) =>
      emit(_derive(state.copyWith(query: query.trim())));

  void sort(int column, bool ascending) =>
      emit(_derive(state.copyWith(sortColumn: column, ascending: ascending)));

  void toggleSelected(T item, bool selected) {
    final ids = {...state.selectedIds};
    selected ? ids.add(idOf(item)) : ids.remove(idOf(item));
    emit(state.copyWith(selectedIds: ids));
  }

  /// Ticks or clears every row the search shows.
  void selectAllVisible(bool selected) => emit(
    state.copyWith(
      selectedIds: selected ? {for (final i in state.visible) idOf(i)} : {},
    ),
  );

  /// After a create or edit form saves, the table updates without
  /// fetching the collection again.
  void upsert(T item) {
    final id = idOf(item);
    final exists = state.all.any((i) => idOf(i) == id);
    final all = exists
        ? [for (final i in state.all) idOf(i) == id ? item : i]
        : [item, ...state.all];
    emit(_derive(state.copyWith(all: all)));
  }

  /// Deletes [items] one by one; stops at the first refusal or error and
  /// returns its reason (null when all were deleted).
  Future<String?> delete(List<T> items) async {
    emit(state.copyWith(isDeleting: true));
    final removed = <String>{};
    String? failure;
    for (final item in items) {
      try {
        final blocked = await deleteBlockedReason(item);
        if (blocked != null) {
          failure = blocked;
          break;
        }
        await deleteItem(item);
        removed.add(idOf(item));
      } catch (error) {
        failure = AppException.from(error).message;
        break;
      }
    }
    emit(
      _derive(
        state.copyWith(
          all: state.all.where((i) => !removed.contains(idOf(i))).toList(),
          selectedIds: state.selectedIds.difference(removed),
          isDeleting: false,
        ),
      ),
    );
    return failure;
  }

  ListState<T> _derive(ListState<T> next) {
    final query = next.query.toLowerCase();
    final visible = next.all
        .where(matchesFilter)
        .where((i) => query.isEmpty || containsSearchQuery(i, query))
        .toList();
    final column = next.sortColumn;
    if (column != null) {
      visible.sort((a, b) {
        final x = sortValue(a, column);
        final y = sortValue(b, column);
        if (x == null || y == null) return 0;
        return next.ascending ? x.compareTo(y) : y.compareTo(x);
      });
    }
    // Ticked rows that a deletion removed are dropped.
    final ids = {for (final i in next.all) idOf(i)};
    return next.copyWith(
      visible: visible,
      selectedIds: next.selectedIds.intersection(ids),
    );
  }
}
