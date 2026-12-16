import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:yas_martix/core/helpers/masking.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/list/admin_list_table.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_colors.dart';
import 'package:yas_martix/admin/features/customers/cubit/customers_cubit.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';
import 'package:yas_martix/core/extensions/price_extension.dart';
import 'package:yas_martix/core/helpers/app_image.dart';

/// Customers table (course video 108). No create (customers sign up in
/// the app) and no delete (see [CustomersCubit]).
class CustomersScreen extends StatelessWidget {
  const CustomersScreen({super.key});

  static final _date = DateFormat("dd MMM yyyy");

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CustomersCubit>();
    final textTheme = Theme.of(context).textTheme;
    return AdminLayout(
      route: AdminRoutes.customers,
      child: AdminListTable<CustomerRecord, CustomersCubit>(
        imagesOf: (c) => [c.user.image],
        createLabel: "",
        onCreate: null,
        canDelete: false,
        onEdit: (customer) => Navigator.of(context).pushNamed(
          AdminRoutes.customerDetails,
          arguments: (customer: customer, orders: cubit.ordersOf(customer)),
        ),
        editTooltip: "View",
        editIcon: Iconsax.eye,
        searchHint: "Search name, email or phone",
        pluralName: "customers",
        describe: (c) => c.user.fullName,
        minWidth: 900,
        columns: const [
          AdminColumn("Customer", sortable: true, size: ColumnSize.L),
          AdminColumn("Email", size: ColumnSize.L),
          AdminColumn("Phone"),
          AdminColumn("Orders", sortable: true, size: ColumnSize.S),
          AdminColumn("Spent", sortable: true),
          AdminColumn("Registered", sortable: true),
        ],
        cells: (context, c) => [
          DataCell(
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: AppImage.provider(c.user.image),
                ),
                const SizedBox(width: YSizes.spaceBtwItems / 2),
                Expanded(
                  child: Text(
                    c.user.fullName,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge!.copyWith(
                      color: AdminColors.link(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          DataCell(
            Text(Masking.email(c.user.email), overflow: TextOverflow.ellipsis),
          ),
          DataCell(Text(Masking.phone(c.user.phoneNumber))),
          DataCell(Text("${cubit.ordersOf(c).length}")),
          DataCell(Text(cubit.spentBy(c).asPrice)),
          DataCell(
            Text(c.registeredAt == null ? "" : _date.format(c.registeredAt!)),
          ),
        ],
      ),
    );
  }
}
