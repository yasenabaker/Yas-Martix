import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';
import 'package:yas_martix/features/checkout/presentation/widgets/billing_amount_row.dart';

class BillingAmountSection extends StatelessWidget {
  final CheckoutSummary summary;

  const BillingAmountSection({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        BillingAmountRow(
          label: "Subtotal",
          amount: summary.subtotal,
          amountStyle: textTheme.bodyMedium,
        ),
        BillingAmountRow(label: "Shipping Fee", amount: summary.shippingFee),
        BillingAmountRow(label: "Tax Fee", amount: summary.taxFee),
        if (summary.discount > 0)
          BillingAmountRow(
            label: "Discount",
            amount: summary.discount,
            isDeduction: true,
            amountStyle: textTheme.labelLarge!.apply(color: YAppColors.success),
          ),
        BillingAmountRow(
          label: "Order Total",
          amount: summary.total,
          amountStyle: textTheme.titleMedium,
        ),
      ],
    );
  }
}
