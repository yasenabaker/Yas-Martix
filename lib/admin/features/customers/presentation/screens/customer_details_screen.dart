import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:yas_martix/admin/core/layout/admin_breakpoints.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/core/widgets/admin_colors.dart';
import 'package:yas_martix/admin/core/widgets/order_status_style.dart';
import 'package:yas_martix/admin/features/customers/cubit/customer_details_cubit.dart';
import 'package:yas_martix/admin/features/dashboard/presentation/widgets/recent_orders_table.dart'
    show itemsLabel;
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/extensions/price_extension.dart';
import 'package:yas_martix/core/helpers/app_image.dart';

/// One customer (course video 109): profile and totals, addresses, orders.
class CustomerDetailsScreen extends StatelessWidget {
  const CustomerDetailsScreen({super.key});

  static final _date = DateFormat("dd MMM yyyy");

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CustomerDetailsCubit>();
    final user = cubit.customer.user;
    final desktop = AdminBreakpoints.isDesktop(context);
    final profile = _profile(context);
    final orders = _orders(context);
    final addresses = _addresses(context);
    return AdminLayout(
      route: AdminRoutes.customers,
      title: user.fullName,
      child: desktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      profile,
                      const SizedBox(height: YSizes.spaceBtwSections),
                      addresses,
                    ],
                  ),
                ),
                const SizedBox(width: YSizes.spaceBtwSections),
                Expanded(flex: 2, child: orders),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                profile,
                const SizedBox(height: YSizes.spaceBtwSections),
                orders,
                const SizedBox(height: YSizes.spaceBtwSections),
                addresses,
              ],
            ),
    );
  }

  Widget _card(BuildContext context, String title, List<Widget> children) =>
      AdminCard(
        padding: const EdgeInsets.all(YSizes.lg),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: YSizes.spaceBtwItems),
              ...children,
            ],
          ),
        ),
      );

  Widget _profile(BuildContext context) {
    final cubit = context.read<CustomerDetailsCubit>();
    final user = cubit.customer.user;
    final textTheme = Theme.of(context).textTheme;
    final live = cubit.orders.where((o) => o.status != OrderStatus.cancelled);
    final spent = live.fold(0.0, (sum, o) => sum + o.total);
    Widget stat(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: textTheme.labelMedium),
          const SizedBox(height: YSizes.xs),
          Text(value, style: textTheme.titleMedium),
        ],
      ),
    );
    return _card(context, "Customer Information", [
      Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundImage: AppImage.provider(user.image),
          ),
          const SizedBox(width: YSizes.spaceBtwItems),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.fullName, style: textTheme.titleLarge),
                Text(user.email, style: textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: YSizes.spaceBtwSections),
      Row(
        children: [
          stat("Username", user.userName.isEmpty ? "-" : user.userName),
          stat("Phone", user.phoneNumber.isEmpty ? "-" : user.phoneNumber),
        ],
      ),
      const SizedBox(height: YSizes.spaceBtwItems),
      Row(
        children: [
          stat("Orders", "${cubit.orders.length}"),
          stat("Spent", spent.asPrice),
        ],
      ),
      const SizedBox(height: YSizes.spaceBtwItems),
      Row(
        children: [
          stat(
            "Registered",
            cubit.customer.registeredAt == null
                ? "-"
                : _date.format(cubit.customer.registeredAt!),
          ),
          stat(
            "Last order",
            cubit.orders.isEmpty
                ? "-"
                : _date.format(
                    cubit.orders
                        .map((o) => o.orderDate)
                        .reduce((a, b) => a.isAfter(b) ? a : b),
                  ),
          ),
        ],
      ),
    ]);
  }

  Widget _addresses(BuildContext context) =>
      BlocBuilder<CustomerDetailsCubit, CustomerDetailsState>(
        builder: (context, state) {
          final textTheme = Theme.of(context).textTheme;
          return _card(context, "Addresses", [
            if (state.isLoading)
              const Padding(
                padding: EdgeInsets.all(YSizes.md),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (state.errorMessage.isNotEmpty)
              Text(state.errorMessage, style: textTheme.bodyMedium)
            else if (state.addresses.isEmpty)
              Text("No saved addresses", style: textTheme.bodyMedium)
            else
              for (final a in state.addresses)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: YSizes.sm),
                  padding: const EdgeInsets.all(YSizes.md),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(YSizes.cardRadiusMd),
                    border: Border.all(
                      color: a.id == state.selectedAddressId
                          ? YAppColors.primary
                          : YAppColors.grey,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(a.name, style: textTheme.titleSmall),
                          ),
                          if (a.id == state.selectedAddressId)
                            Text(
                              "Default",
                              style: textTheme.labelMedium!.copyWith(
                                color: AdminColors.link(context),
                              ),
                            ),
                        ],
                      ),
                      Text(a.phoneNumber, style: textTheme.bodySmall),
                      Text(a.fullAddress, style: textTheme.bodyMedium),
                    ],
                  ),
                ),
          ]);
        },
      );

  Widget _orders(BuildContext context) {
    final cubit = context.read<CustomerDetailsCubit>();
    final textTheme = Theme.of(context).textTheme;
    final orders = [...cubit.orders]
      ..sort((a, b) => b.orderDate.compareTo(a.orderDate));
    return _card(context, "Orders", [
      if (orders.isEmpty)
        Text("No orders yet", style: textTheme.bodyMedium)
      else
        for (final o in orders)
          Container(
            margin: const EdgeInsets.only(bottom: YSizes.sm),
            padding: const EdgeInsets.symmetric(vertical: YSizes.sm),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: YAppColors.grey.withValues(alpha: 0.4),
                ),
              ),
            ),
            // Two lines, so it reads on a phone too.
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        o.number,
                        style: textTheme.bodyLarge!.copyWith(
                          color: AdminColors.link(context),
                        ),
                      ),
                    ),
                    OrderStatusChip(status: o.status),
                  ],
                ),
                const SizedBox(height: YSizes.xs),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "${_date.format(o.orderDate)} · ${itemsLabel(o.itemsCount)}",
                        style: textTheme.bodySmall,
                      ),
                    ),
                    Text(o.total.asPrice, style: textTheme.titleSmall),
                  ],
                ),
              ],
            ),
          ),
    ]);
  }
}
