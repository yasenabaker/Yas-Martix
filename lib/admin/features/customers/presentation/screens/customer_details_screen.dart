import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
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
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/common/widgets/texts/sensitive_text.dart';
import 'package:yas_martix/core/data/models/address_model.dart';
import 'package:yas_martix/core/helpers/masking.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/core/extensions/price_extension.dart';
import 'package:yas_martix/core/helpers/app_image.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

/// One customer, laid out as in course video 109: "Customer Information"
/// and "Shipping Address" on the left; on the right the orders, with the
/// total spent and a search box. An order opens its details page.
class CustomerDetailsScreen extends StatefulWidget {
  const CustomerDetailsScreen({super.key});

  static final date = DateFormat("dd MMM yyyy");

  @override
  State<CustomerDetailsScreen> createState() => _CustomerDetailsScreenState();
}

class _CustomerDetailsScreenState extends State<CustomerDetailsScreen> {
  String _query = "";

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CustomerDetailsCubit>();
    final desktop = AdminBreakpoints.isDesktop(context);
    final info = _info(context);
    final address = _address(context);
    final orders = _orders(context);
    return AdminLayout(
      route: AdminRoutes.customers,
      title: cubit.customer.user.fullName,
      child: desktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      info,
                      const SizedBox(height: YSizes.spaceBtwSections),
                      address,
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
                info,
                const SizedBox(height: YSizes.spaceBtwSections),
                address,
                const SizedBox(height: YSizes.spaceBtwSections),
                orders,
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

  /// "Label" on the left, value on the right, as in the course.
  static Widget _line(
    BuildContext context,
    String label,
    String value, {
    SensitiveKind? sensitive,
    String suffix = "",
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: YSizes.spaceBtwItems),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(label, style: textTheme.labelLarge)),
          Expanded(
            child: sensitive == null
                ? Text(value.isEmpty ? "-" : value, style: textTheme.bodyLarge)
                : SensitiveText(
                    value,
                    kind: sensitive,
                    suffix: suffix,
                    style: textTheme.bodyLarge,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _info(BuildContext context) {
    final cubit = context.read<CustomerDetailsCubit>();
    final user = cubit.customer.user;
    final textTheme = Theme.of(context).textTheme;
    final last = cubit.lastOrder;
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
                Text(
                  user.fullName,
                  style: textTheme.titleLarge,
                  overflow: TextOverflow.ellipsis,
                ),
                SensitiveText(
                  user.email,
                  kind: SensitiveKind.email,
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
      const Divider(height: YSizes.spaceBtwSections * 2),
      _line(context, "Username", user.userName),
      BlocBuilder<CustomerDetailsCubit, CustomerDetailsState>(
        builder: (context, state) =>
            _line(context, "Country", _default(state)?.country ?? ""),
      ),
      _line(
        context,
        "Phone Number",
        user.phoneNumber,
        sensitive: SensitiveKind.phone,
      ),
      const Divider(height: YSizes.spaceBtwSections),
      _line(
        context,
        "Last Order",
        last == null
            ? ""
            : "${CustomerDetailsScreen.date.format(last.orderDate)}, ${last.number}",
      ),
      _line(context, "Average Order", cubit.averageOrderValue.asPrice),
      _line(
        context,
        "Registered",
        cubit.customer.registeredAt == null
            ? ""
            : CustomerDetailsScreen.date.format(cubit.customer.registeredAt!),
      ),
    ]);
  }

  static AddressModel? _default(CustomerDetailsState state) {
    if (state.addresses.isEmpty) return null;
    return state.addresses.firstWhere(
      (a) => a.id == state.selectedAddressId,
      orElse: () => state.addresses.first,
    );
  }

  Widget _address(
    BuildContext context,
  ) => BlocBuilder<CustomerDetailsCubit, CustomerDetailsState>(
    builder: (context, state) {
      final textTheme = Theme.of(context).textTheme;
      final a = _default(state);
      final others = state.addresses.length - 1;
      return _card(context, "Shipping Address", [
        if (state.isLoading)
          const Padding(
            padding: EdgeInsets.all(YSizes.md),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (state.errorMessage.isNotEmpty)
          Text(state.errorMessage, style: textTheme.bodyMedium)
        else if (a == null)
          Text("No saved addresses", style: textTheme.bodyMedium)
        else ...[
          _line(context, "Name", a.name),
          _line(context, "Country", a.country),
          _line(
            context,
            "Phone Number",
            a.phoneNumber,
            sensitive: SensitiveKind.phone,
          ),
          _line(
            context,
            "Address",
            a.street,
            sensitive: SensitiveKind.street,
            suffix: [
              a.city,
              a.state,
            ].where((p) => p.isNotEmpty).map((p) => ", $p").join(),
          ),
          if (others > 0)
            Text(
              "+ $others more saved ${others == 1 ? "address" : "addresses"}",
              style: textTheme.labelMedium,
            ),
        ],
      ]);
    },
  );

  Future<void> _open(BuildContext context, OrderModel order) async {
    final cubit = context.read<CustomerDetailsCubit>();
    final navigator = Navigator.of(context);
    try {
      final args = await cubit.detailsOf(order);
      await navigator.pushNamed(AdminRoutes.orderDetails, arguments: args);
    } catch (error) {
      if (context.mounted) {
        YLoaders.error(
          context,
          "Oh snap!",
          message: AppException.from(error).message,
        );
      }
    }
  }

  Widget _orders(BuildContext context) {
    final cubit = context.read<CustomerDetailsCubit>();
    final textTheme = Theme.of(context).textTheme;
    final mobile = AdminBreakpoints.isMobile(context);
    final q = _query.trim().toLowerCase();
    final orders = [
      for (final o in cubit.orders)
        if (q.isEmpty ||
            o.number.toLowerCase().contains(q) ||
            o.status.name.contains(q))
          o,
    ]..sort((a, b) => b.orderDate.compareTo(a.orderDate));
    return _card(context, "Orders", [
      Text.rich(
        TextSpan(
          style: textTheme.bodyLarge,
          children: [
            const TextSpan(text: "Total Spent "),
            TextSpan(
              text: cubit.totalSpent.asPrice,
              style: TextStyle(
                color: AdminColors.link(context),
                fontWeight: FontWeight.w600,
              ),
            ),
            TextSpan(
              text:
                  " on ${cubit.orders.length} ${cubit.orders.length == 1 ? "order" : "orders"}",
            ),
          ],
        ),
      ),
      const SizedBox(height: YSizes.spaceBtwItems),
      TextField(
        onChanged: (v) => setState(() => _query = v),
        decoration: const InputDecoration(
          prefixIcon: Icon(Iconsax.search_normal),
          hintText: "Search order or status",
          isDense: true,
        ),
      ),
      const SizedBox(height: YSizes.spaceBtwItems),
      if (orders.isEmpty)
        Padding(
          padding: const EdgeInsets.all(YSizes.md),
          child: Text(
            cubit.orders.isEmpty ? "No orders yet" : "No matching orders",
            style: textTheme.bodyMedium,
          ),
        )
      else if (mobile)
        for (final o in orders) _MobileOrderRow(order: o, onTap: _open)
      else ...[
        const _OrderRow.header(),
        for (final o in orders) _OrderRow(order: o, onTap: _open),
      ],
    ]);
  }
}

/// A row of the orders table: Order ID, Date, Items, Status, Amount.
class _OrderRow extends StatelessWidget {
  final OrderModel? order;
  final Future<void> Function(BuildContext, OrderModel)? onTap;

  const _OrderRow({required OrderModel this.order, required this.onTap});
  const _OrderRow.header() : order = null, onTap = null;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final o = order;
    Widget cell(int flex, Widget child) => Expanded(flex: flex, child: child);
    Text head(String t) => Text(t, style: textTheme.titleSmall);
    final row = Container(
      height: o == null ? 48 : 56,
      padding: const EdgeInsets.symmetric(horizontal: YSizes.sm),
      decoration: BoxDecoration(
        color: o == null ? AdminColors.page(context) : null,
        borderRadius: o == null
            ? BorderRadius.circular(YSizes.borderRadiusMd)
            : null,
        border: o == null
            ? null
            : Border(
                bottom: BorderSide(
                  color: YAppColors.grey.withValues(alpha: 0.4),
                ),
              ),
      ),
      child: Row(
        children: o == null
            ? [
                cell(3, head("Order ID")),
                cell(3, head("Date")),
                cell(2, head("Items")),
                cell(3, head("Status")),
                cell(2, head("Amount")),
              ]
            : [
                cell(
                  3,
                  Text(
                    o.number,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge!.copyWith(
                      color: AdminColors.link(context),
                    ),
                  ),
                ),
                cell(3, Text(CustomerDetailsScreen.date.format(o.orderDate))),
                cell(2, Text(itemsLabel(o.itemsCount))),
                cell(
                  3,
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OrderStatusChip(status: o.status),
                  ),
                ),
                cell(2, Text(o.total.asPrice, style: textTheme.titleSmall)),
              ],
      ),
    );
    if (o == null) return row;
    return Semantics(
      button: true,
      label: "Open order ${o.number}",
      child: InkWell(onTap: () => onTap!(context, o), child: row),
    );
  }
}

/// The same order on a phone, in two lines.
class _MobileOrderRow extends StatelessWidget {
  final OrderModel order;
  final Future<void> Function(BuildContext, OrderModel) onTap;

  const _MobileOrderRow({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final o = order;
    return Semantics(
      button: true,
      label: "Open order ${o.number}",
      child: InkWell(
        onTap: () => onTap(context, o),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: YSizes.sm),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: YAppColors.grey.withValues(alpha: 0.4)),
            ),
          ),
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
                      "${CustomerDetailsScreen.date.format(o.orderDate)} · ${itemsLabel(o.itemsCount)}",
                      style: textTheme.bodySmall,
                    ),
                  ),
                  Text(o.total.asPrice, style: textTheme.titleSmall),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
