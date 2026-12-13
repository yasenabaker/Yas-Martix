import 'package:flutter/material.dart';
import 'package:yas_martix/core/extensions/price_extension.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// One "label .... $amount" line of the bill.
class BillingAmountRow extends StatelessWidget {
  final String label;
  final double amount;
  final TextStyle? amountStyle;
  final bool isDeduction;

  const BillingAmountRow({
    super.key,
    required this.label,
    required this.amount,
    this.amountStyle,
    this.isDeduction = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: YSizes.spaceBtwItems / 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(
            "${isDeduction ? "-" : ""}${amount.asPrice}",
            style: amountStyle ?? Theme.of(context).textTheme.labelLarge,
          ),
        ],
      ),
    );
  }
}
