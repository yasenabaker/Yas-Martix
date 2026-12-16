import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/texts/sensitive_text.dart';
import 'package:yas_martix/core/helpers/masking.dart';
import 'package:yas_martix/core/common/widgets/images/app_picture.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:yas_martix/admin/core/layout/admin_breakpoints.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/core/widgets/order_status_style.dart';
import 'package:yas_martix/admin/features/orders/cubit/order_details_cubit.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/order_item_model.dart';
import 'package:yas_martix/core/data/models/order_stock.dart';
import 'package:yas_martix/core/extensions/payment_method_extension.dart';
import 'package:yas_martix/core/extensions/price_extension.dart';
import 'package:yas_martix/core/helpers/app_image.dart';

/// One order (course video 107): info and status, the lines and totals,
/// the customer, address and payment. Before a pending order is confirmed
/// its prices are compared with the store (SEC-05).
class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key});

  static final _date = DateFormat("dd MMM yyyy, HH:mm");

  @override
  Widget build(BuildContext context) {
    final desktop = AdminBreakpoints.isDesktop(context);
    return BlocConsumer<OrderDetailsCubit, OrderDetailsState>(
      listener: (context, state) {
        if (state.saved) {
          YLoaders.success(
            context,
            "Status changed to ${state.order.status.label}",
          );
        } else if (state.errorMessage.isNotEmpty) {
          YLoaders.error(
            context,
            "Status not changed",
            message: state.errorMessage,
          );
        }
      },
      builder: (context, state) {
        final main = [
          _info(context, state),
          if (state.order.status == OrderStatus.pending) _priceCheck(context),
          _items(context, state),
        ];
        final side = [
          _customer(context),
          _contact(context),
          _shipping(context, state),
          _billing(context),
        ];
        return PopScope(
          canPop: false,
          // The table gets the changed order back.
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) Navigator.of(context).pop(state.order);
          },
          child: AdminLayout(
            route: AdminRoutes.orders,
            title: "Order ${state.order.number}",
            child: desktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: _stack(main)),
                      const SizedBox(width: YSizes.spaceBtwSections),
                      Expanded(child: _stack(side)),
                    ],
                  )
                : _stack([...main, ...side]),
          ),
        );
      },
    );
  }

  Widget _stack(List<Widget> cards) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < cards.length; i++) ...[
        if (i > 0) const SizedBox(height: YSizes.spaceBtwSections),
        cards[i],
      ],
    ],
  );

  Widget _card(BuildContext context, String title, List<Widget> children) =>
      AdminCard(
        padding: const EdgeInsets.all(YSizes.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: YSizes.spaceBtwItems),
            ...children,
          ],
        ),
      );

  Widget _field(BuildContext context, String label, Widget value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelMedium),
      const SizedBox(height: YSizes.xs),
      value,
    ],
  );

  Widget _info(BuildContext context, OrderDetailsState state) {
    final order = state.order;
    final cubit = context.read<OrderDetailsCubit>();
    final textTheme = Theme.of(context).textTheme;
    return _card(context, "Order Information", [
      Wrap(
        spacing: YSizes.spaceBtwSections,
        runSpacing: YSizes.spaceBtwItems,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          _field(
            context,
            "Date",
            Text(_date.format(order.orderDate), style: textTheme.bodyLarge),
          ),
          _field(
            context,
            "Items",
            Text("${order.itemsCount}", style: textTheme.bodyLarge),
          ),
          _field(
            context,
            "Total",
            Text(order.total.asPrice, style: textTheme.titleMedium),
          ),
          // As in the course, the payment method sits with the order.
          _field(
            context,
            "Payment Method",
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 28,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: YAppColors.light,
                    borderRadius: BorderRadius.circular(YSizes.borderRadiusSm),
                  ),
                  child: AppPicture(order.paymentMethod.image),
                ),
                const SizedBox(width: YSizes.sm),
                Text(order.paymentMethod.label, style: textTheme.bodyLarge),
              ],
            ),
          ),
          _field(
            context,
            "Status",
            SizedBox(
              width: 200,
              child: DropdownButtonFormField<OrderStatus>(
                key: ValueKey(order.status),
                initialValue: order.status,
                isDense: true,
                icon: state.isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Iconsax.arrow_down_1),
                decoration: const InputDecoration(isDense: true),
                items: [
                  for (final s in OrderStatus.values)
                    DropdownMenuItem(
                      value: s,
                      child: OrderStatusChip(status: s),
                    ),
                ],
                onChanged: state.isSaving
                    ? null
                    : (s) => s == null ? null : cubit.changeStatus(s),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: YSizes.spaceBtwItems),
      Text(
        OrderStock.holdsStock(order.status)
            ? "Its pieces have left the stock. Cancelling puts them back."
            : "Confirming (Processing) takes its pieces from the stock.",
        style: textTheme.bodySmall,
      ),
    ]);
  }

  Widget _priceCheck(BuildContext context) {
    final issues = context.read<OrderDetailsCubit>().priceIssues;
    final ok = issues.isEmpty;
    final color = ok ? YAppColors.success : YAppColors.warning;
    return AdminCard(
      padding: const EdgeInsets.all(YSizes.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ok ? Iconsax.tick_circle : Iconsax.warning_2, color: color),
          const SizedBox(width: YSizes.spaceBtwItems),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ok
                      ? "Prices match the store"
                      : "Check the prices before confirming",
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium!.copyWith(color: color),
                ),
                const SizedBox(height: YSizes.xs),
                if (ok)
                  const Text(
                    "Every line has the store's current price and the totals add up.",
                  )
                else
                  for (final issue in issues) Text("• ${issue.message}"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _items(BuildContext context, OrderDetailsState state) {
    final order = state.order;
    final textTheme = Theme.of(context).textTheme;
    Widget total(String label, double value, {bool bold = false}) => Padding(
      padding: const EdgeInsets.only(top: YSizes.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: bold ? textTheme.titleMedium : textTheme.bodyMedium,
            ),
          ),
          Text(
            value.asPrice,
            style: bold ? textTheme.titleMedium : textTheme.bodyLarge,
          ),
        ],
      ),
    );
    return _card(context, "Items", [
      for (final item in order.items) _ItemRow(item: item),
      const Divider(height: YSizes.spaceBtwSections),
      total("Subtotal", order.subtotal),
      if (order.discount > 0)
        total(
          order.couponCode.isEmpty
              ? "Discount"
              : "Discount (${order.couponCode})",
          -order.discount,
        ),
      total("Shipping", order.shippingFee),
      total("Tax", order.taxFee),
      const Divider(height: YSizes.spaceBtwSections),
      total("Total", order.total, bold: true),
    ]);
  }

  /// "Label  value" lines, as in the course's side cards.
  Widget _line(
    BuildContext context,
    String label,
    String value, {
    SensitiveKind? sensitive,
    String suffix = "",
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: YSizes.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 90, child: Text(label, style: textTheme.labelLarge)),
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

  Widget _customer(BuildContext context) {
    final user = context.read<OrderDetailsCubit>().customer?.user;
    final textTheme = Theme.of(context).textTheme;
    return _card(context, "Customer", [
      if (user == null)
        Text("Customer account not found", style: textTheme.bodyMedium)
      else
        Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundImage: AppImage.provider(user.image),
            ),
            const SizedBox(width: YSizes.spaceBtwItems),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.fullName, style: textTheme.titleMedium),
                  SensitiveText(
                    user.email,
                    kind: SensitiveKind.email,
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
    ]);
  }

  /// Who to call about the order: the account, else the address.
  Widget _contact(BuildContext context) {
    final cubit = context.read<OrderDetailsCubit>();
    final user = cubit.customer?.user;
    final address = cubit.state.order.address;
    return _card(context, "Contact Person", [
      _line(context, "Name", user?.fullName ?? address.name),
      _line(
        context,
        "Email",
        user?.email ?? "",
        sensitive: SensitiveKind.email,
      ),
      _line(
        context,
        "Phone",
        (user?.phoneNumber.isNotEmpty ?? false)
            ? user!.phoneNumber
            : address.phoneNumber,
        sensitive: SensitiveKind.phone,
      ),
    ]);
  }

  Widget _shipping(BuildContext context, OrderDetailsState state) {
    final a = state.order.address;
    return _card(context, "Shipping Address", [
      _line(context, "Name", a.name),
      _line(context, "Phone", a.phoneNumber, sensitive: SensitiveKind.phone),
      _line(
        context,
        "Address",
        a.street,
        sensitive: SensitiveKind.street,
        suffix: [
          a.city,
          a.state,
          a.country,
        ].where((p) => p.isNotEmpty).map((p) => ", $p").join(),
      ),
    ]);
  }

  /// The app asks for one address; the bill goes to it too.
  Widget _billing(BuildContext context) => _card(context, "Billing Address", [
    Text(
      "Same as the shipping address",
      style: Theme.of(context).textTheme.bodyMedium,
    ),
  ]);
}

class _ItemRow extends StatelessWidget {
  final OrderItemModel item;

  const _ItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final option = [item.color, item.size].whereType<String>().join(" / ");
    return Padding(
      padding: const EdgeInsets.only(bottom: YSizes.spaceBtwItems),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            padding: const EdgeInsets.all(YSizes.xs),
            decoration: BoxDecoration(
              color: YAppColors.light,
              borderRadius: BorderRadius.circular(YSizes.borderRadiusMd),
            ),
            child: item.image.isEmpty ? null : AppPicture(item.image),
          ),
          const SizedBox(width: YSizes.spaceBtwItems),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: textTheme.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (option.isNotEmpty) Text(option, style: textTheme.bodySmall),
                Text(
                  "${item.unitPrice.asPrice} × ${item.quantity}",
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: YSizes.sm),
          Text(item.totalPrice.asPrice, style: textTheme.titleSmall),
        ],
      ),
    );
  }
}
