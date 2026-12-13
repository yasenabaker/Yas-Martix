import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';

class BillingAmountSection extends StatelessWidget {
  final CheckoutSummary summary;

  const BillingAmountSection({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    Widget row(
      String label,
      double amount, {
      TextStyle? style,
      bool negative = false,
    }) {
      return Padding(
        padding: const EdgeInsets.only(bottom: YSizes.spaceBtwItems / 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
            Text(
              "${negative ? "-" : ""}\$${amount.toStringAsFixed(2)}",
              style: style ?? Theme.of(context).textTheme.labelLarge,
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        row(
          "Subtotal",
          summary.subtotal,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        row("Shipping Fee", summary.shippingFee),
        row("Tax Fee", summary.taxFee),
        if (summary.discount > 0)
          row(
            "Discount",
            summary.discount,
            negative: true,
            style: Theme.of(
              context,
            ).textTheme.labelLarge!.apply(color: YAppColors.success),
          ),
        row(
          "Order Total",
          summary.total,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}
