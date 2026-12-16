import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/images/app_picture.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/layout/admin_breakpoints.dart';
import 'package:yas_martix/admin/core/list/base_list_cubit.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/core/widgets/admin_loader.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// One table column: its heading, whether it sorts, its share of width.
class AdminColumn {
  final String label;
  final bool sortable;
  final bool numeric;
  final ColumnSize size;
  final double? fixedWidth;

  const AdminColumn(
    this.label, {
    this.sortable = false,
    this.numeric = false,
    this.size = ColumnSize.M,
    this.fixedWidth,
  });
}

/// Asks before deleting; returns true when the admin confirms.
Future<bool> confirmDelete(BuildContext context, String what) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Delete?"),
      content: Text("$what will be deleted. This cannot be undone."),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: YAppColors.error),
          child: const Text("Delete"),
        ),
      ],
    ),
  );
  return answer ?? false;
}

/// The table every admin list page uses (course videos 71-72, 92-95):
/// create button and search on top, sortable columns, ticked rows,
/// edit and delete per row, delete for all ticked rows, 10 rows a page.
class AdminListTable<T, C extends BaseListCubit<T>> extends StatelessWidget {
  final String createLabel;
  final VoidCallback? onCreate;
  final String searchHint;
  final List<AdminColumn> columns;
  final List<DataCell> Function(BuildContext context, T item) cells;
  final void Function(T item)? onEdit;

  /// How a row is named in the delete question, e.g. 'The category "Shoes"'.
  final String Function(T item) describe;
  final String pluralName;

  /// Below this width the table scrolls sideways.
  final double minWidth;

  /// Shown under the search (e.g. filter chips).
  final Widget? header;

  /// The row action: "Edit" with a pen, or e.g. "View" with an eye.
  final String editTooltip;
  final IconData editIcon;

  /// False hides the delete buttons and the row ticks' delete action.
  final bool canDelete;

  /// The pictures a row shows; they start loading as soon as the list
  /// arrives, so rows appear with their pictures (ISSUES_LOG UI-02).
  final Iterable<String> Function(T item)? imagesOf;

  const AdminListTable({
    super.key,
    required this.createLabel,
    required this.onCreate,
    required this.searchHint,
    required this.columns,
    required this.cells,
    required this.describe,
    required this.pluralName,
    this.onEdit,
    this.minWidth = 760,
    this.header,
    this.editTooltip = "Edit",
    this.editIcon = Iconsax.edit,
    this.canDelete = true,
    this.imagesOf,
  });

  Future<void> _delete(BuildContext context, List<T> items) async {
    final what = items.length == 1
        ? describe(items.single)
        : "${items.length} $pluralName";
    if (!await confirmDelete(context, what)) return;
    if (!context.mounted) return;
    final failure = await context.read<C>().delete(items);
    if (!context.mounted) return;
    failure == null
        ? YLoaders.success(context, "Deleted")
        : YLoaders.error(context, "Not deleted", message: failure);
  }

  @override
  Widget build(BuildContext context) {
    final mobile = AdminBreakpoints.isMobile(context);
    final cubit = context.read<C>();
    final search = TextField(
      onChanged: cubit.search,
      decoration: InputDecoration(
        prefixIcon: const Icon(Iconsax.search_normal),
        hintText: searchHint,
        isDense: true,
      ),
    );
    final create = onCreate == null
        ? const SizedBox.shrink()
        : SizedBox(
            width: mobile ? double.infinity : 280,
            child: AppButton(text: createLabel, onPressed: onCreate),
          );

    return AdminCard(
      child: BlocConsumer<C, ListState<T>>(
        listenWhen: (previous, current) =>
            (current.errorMessage.isNotEmpty &&
                current.errorMessage != previous.errorMessage) ||
            (previous.isLoading && !current.isLoading),
        listener: (context, state) {
          if (state.errorMessage.isNotEmpty) {
            YLoaders.error(context, "Oh snap!", message: state.errorMessage);
          } else if (imagesOf != null) {
            AppPicture.preload(context, state.all.expand(imagesOf!));
          }
        },
        builder: (context, state) {
          final selected = state.visible
              .where((i) => state.selectedIds.contains(cubit.idOf(i)))
              .toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (mobile) ...[
                create,
                const SizedBox(height: YSizes.spaceBtwItems),
                search,
              ] else
                Row(
                  children: [
                    create,
                    const Spacer(),
                    SizedBox(width: 380, child: search),
                  ],
                ),
              if (header != null) ...[
                const SizedBox(height: YSizes.spaceBtwItems),
                header!,
              ],
              if (canDelete && selected.isNotEmpty) ...[
                const SizedBox(height: YSizes.spaceBtwItems),
                Wrap(
                  spacing: YSizes.spaceBtwItems,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      "${selected.length} selected",
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    TextButton.icon(
                      onPressed: state.isDeleting
                          ? null
                          : () => _delete(context, selected),
                      style: TextButton.styleFrom(
                        foregroundColor: YAppColors.error,
                      ),
                      icon: const Icon(Iconsax.trash, size: YSizes.iconSm),
                      label: const Text("Delete selected"),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: YSizes.spaceBtwItems),
              SizedBox(
                // Heading + 10 rows of 64 + the page footer.
                height: 56 + 10 * 64 + 64,
                child: state.isLoading
                    ? const AdminLoader()
                    : PaginatedDataTable2(
                        rowsPerPage: 10,
                        availableRowsPerPage: const [10, 25, 50],
                        minWidth: minWidth,
                        // Room around the thumbnails so rows don't touch.
                        dataRowHeight: 64,
                        columnSpacing: YSizes.md,
                        horizontalMargin: YSizes.md,
                        wrapInCard: false,
                        renderEmptyRowsInTheEnd: false,
                        showCheckboxColumn: canDelete,
                        // The table has its own checkbox theme; use the app's.
                        headingCheckboxTheme: Theme.of(context).checkboxTheme,
                        datarowCheckboxTheme: Theme.of(context).checkboxTheme,
                        onSelectAll: (value) =>
                            cubit.selectAllVisible(value ?? false),
                        sortColumnIndex: state.sortColumn,
                        sortAscending: state.ascending,
                        headingRowDecoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? YAppColors.dark
                              : YAppColors.primaryBackground,
                          borderRadius: BorderRadius.circular(
                            YSizes.borderRadiusMd,
                          ),
                        ),
                        empty: Center(
                          child: Text(
                            state.query.isEmpty
                                ? "No $pluralName yet"
                                : 'No $pluralName match "${state.query}"',
                          ),
                        ),
                        columns: [
                          for (final column in columns)
                            DataColumn2(
                              label: Text(column.label),
                              numeric: column.numeric,
                              size: column.size,
                              fixedWidth: column.fixedWidth,
                              onSort: column.sortable ? cubit.sort : null,
                            ),
                          const DataColumn2(
                            label: Text("Action"),
                            fixedWidth: 110,
                          ),
                        ],
                        source: _Source<T>(
                          items: state.visible,
                          selectedIds: state.selectedIds,
                          idOf: cubit.idOf,
                          cells: (item) => [
                            ...cells(context, item),
                            DataCell(
                              Row(
                                children: [
                                  if (onEdit != null)
                                    IconButton(
                                      tooltip: editTooltip,
                                      onPressed: () => onEdit!(item),
                                      icon: Icon(
                                        editIcon,
                                        color: YAppColors.primary,
                                      ),
                                    ),
                                  if (canDelete)
                                    IconButton(
                                      tooltip: "Delete",
                                      onPressed: state.isDeleting
                                          ? null
                                          : () => _delete(context, [item]),
                                      icon: const Icon(
                                        Iconsax.trash,
                                        color: YAppColors.error,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                          onSelect: cubit.toggleSelected,
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Source<T> extends DataTableSource {
  final List<T> items;
  final Set<String> selectedIds;
  final String Function(T item) idOf;
  final List<DataCell> Function(T item) cells;
  final void Function(T item, bool selected) onSelect;

  _Source({
    required this.items,
    required this.selectedIds,
    required this.idOf,
    required this.cells,
    required this.onSelect,
  });

  @override
  DataRow? getRow(int index) {
    final item = items[index];
    return DataRow2(
      selected: selectedIds.contains(idOf(item)),
      onSelectChanged: (value) => onSelect(item, value ?? false),
      cells: cells(item),
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => items.length;

  @override
  int get selectedRowCount =>
      items.where((i) => selectedIds.contains(idOf(i))).length;
}
