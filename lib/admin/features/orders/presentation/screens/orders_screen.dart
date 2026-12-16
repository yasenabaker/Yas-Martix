import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/list/admin_list_table.dart';
import 'package:yas_martix/admin/core/list/base_list_cubit.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_colors.dart';
import 'package:yas_martix/admin/core/widgets/order_status_style.dart';
import 'package:yas_martix/admin/features/dashboard/presentation/widgets/recent_orders_table.dart'
    show itemsLabel;
import 'package:yas_martix/admin/features/orders/cubit/orders_cubit.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/extensions/price_extension.dart';

/// Orders table (course videos 105-106). Orders are placed by customers,
/// so there is no create button; the eye opens the details.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  static final _date = DateFormat("dd MMM yyyy");

  Future<void> _open(BuildContext context, OrderModel order) async {
    final cubit = context.read<OrdersCubit>();
    final updated = await Navigator.of(context).pushNamed(
      AdminRoutes.orderDetails,
      arguments: (
        order: order,
        customer: cubit.customers[order.userId],
        products: cubit.products,
        coupons: cubit.coupons,
        settings: cubit.settings,
      ),
    );
    if (updated is OrderModel) cubit.upsert(updated);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    final textTheme = Theme.of(context).textTheme;
    return AdminLayout(
      route: AdminRoutes.orders,
      child: AdminListTable<OrderModel, OrdersCubit>(
        createLabel: "",
        onCreate: null,
        onEdit: (order) => _open(context, order),
        editTooltip: "View",
        editIcon: Iconsax.eye,
        searchHint: "Search order, customer or email",
        pluralName: "orders",
        describe: (order) => "Order ${order.number}",
        minWidth: 900,
        header: BlocBuilder<OrdersCubit, ListState<OrderModel>>(
          builder: (context, _) => Wrap(
            spacing: YSizes.sm,
            runSpacing: YSizes.sm,
            children: [
              ChoiceChip(
                label: Text("All (${cubit.state.all.length})"),
                selected: cubit.statusFilter == null,
                onSelected: (_) => cubit.filterStatus(null),
              ),
              for (final status in OrderStatus.values)
                ChoiceChip(
                  label: Text("${status.label} (${cubit.countOf(status)})"),
                  selected: cubit.statusFilter == status,
                  onSelected: (_) => cubit.filterStatus(status),
                ),
            ],
          ),
        ),
        columns: const [
          AdminColumn("Order ID", sortable: true, fixedWidth: 140),
          AdminColumn("Customer", size: ColumnSize.L),
          AdminColumn("Date", sortable: true),
          AdminColumn("Items", size: ColumnSize.S),
          AdminColumn("Status"),
          AdminColumn("Amount", sortable: true, numeric: true),
        ],
        cells: (context, order) {
          final warning =
              order.status == OrderStatus.pending &&
              cubit.priceIssues(order).isNotEmpty;
          return [
            DataCell(
              Row(
                children: [
                  Text(
                    order.number,
                    style: textTheme.bodyLarge!.copyWith(
                      color: AdminColors.link(context),
                    ),
                  ),
                  if (warning) ...[
                    const SizedBox(width: YSizes.xs),
                    const Tooltip(
                      message: "Prices differ from the store: check it",
                      child: Icon(
                        Iconsax.warning_2,
                        size: YSizes.iconSm,
                        color: YAppColors.warning,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            DataCell(
              Text(cubit.customerName(order), overflow: TextOverflow.ellipsis),
            ),
            DataCell(Text(_date.format(order.orderDate))),
            DataCell(Text(itemsLabel(order.itemsCount))),
            DataCell(OrderStatusChip(status: order.status)),
            DataCell(Text(order.total.asPrice)),
          ];
        },
      ),
    );
  }
}
