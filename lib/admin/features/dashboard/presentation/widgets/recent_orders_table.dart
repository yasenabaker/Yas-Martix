import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:yas_martix/admin/core/widgets/admin_colors.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/core/widgets/order_status_style.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/extensions/price_extension.dart';

/// "1 Item", "2 Items" (the course writes "1 Items").
String itemsLabel(int count) => count == 1 ? "1 Item" : "$count Items";

/// Recent orders, 10 per page (course video 76: DataTable2).
class RecentOrdersTable extends StatefulWidget {
  final List<OrderModel> orders;

  const RecentOrdersTable({super.key, required this.orders});

  @override
  State<RecentOrdersTable> createState() => _RecentOrdersTableState();
}

class _RecentOrdersTableState extends State<RecentOrdersTable> {
  int? _sortColumn;
  bool _ascending = false;

  List<OrderModel> get _sorted {
    final list = [...widget.orders];
    switch (_sortColumn) {
      case 0:
        list.sort((a, b) => a.number.compareTo(b.number));
      case 1:
        list.sort((a, b) => a.orderDate.compareTo(b.orderDate));
      case 4:
        list.sort((a, b) => a.total.compareTo(b.total));
      default:
        return list;
    }
    return _ascending ? list : list.reversed.toList();
  }

  void _sort(int column, bool ascending) => setState(() {
    _sortColumn = column;
    _ascending = ascending;
  });

  @override
  Widget build(BuildContext context) {
    final orders = _sorted;
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AdminCardTitle(
            icon: Iconsax.box,
            title: "Recent Orders",
            color: YAppColors.primary,
          ),
          const SizedBox(height: YSizes.spaceBtwItems),
          SizedBox(
            height: 620,
            child: PaginatedDataTable2(
              rowsPerPage: 10,
              availableRowsPerPage: const [10, 25, 50],
              minWidth: 720,
              columnSpacing: YSizes.md,
              horizontalMargin: YSizes.md,
              wrapInCard: false,
              renderEmptyRowsInTheEnd: false,
              sortColumnIndex: _sortColumn,
              sortAscending: _ascending,
              headingRowDecoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? YAppColors.dark
                    : YAppColors.primaryBackground,
                borderRadius: BorderRadius.circular(YSizes.borderRadiusMd),
              ),
              empty: const Center(child: Text("No orders yet")),
              columns: [
                DataColumn2(label: const Text("Order ID"), onSort: _sort),
                DataColumn2(label: const Text("Date"), onSort: _sort),
                const DataColumn2(label: Text("Items"), size: ColumnSize.S),
                const DataColumn2(label: Text("Status")),
                DataColumn2(
                  label: const Text("Amount"),
                  numeric: true,
                  onSort: _sort,
                ),
              ],
              source: _OrdersSource(orders, context),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrdersSource extends DataTableSource {
  final List<OrderModel> orders;
  final BuildContext context;

  _OrdersSource(this.orders, this.context);

  static final _date = DateFormat("dd MMM yyyy");

  @override
  DataRow? getRow(int index) {
    final order = orders[index];
    return DataRow2(
      cells: [
        DataCell(
          Text(
            order.number,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge!.copyWith(color: AdminColors.link(context)),
          ),
        ),
        DataCell(Text(_date.format(order.orderDate))),
        DataCell(Text(itemsLabel(order.itemsCount))),
        DataCell(OrderStatusChip(status: order.status)),
        DataCell(Text(order.total.asPrice)),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => orders.length;

  @override
  int get selectedRowCount => 0;
}
