import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/sizes.dart';

class BillingAmountSection extends StatelessWidget {
  const BillingAmountSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        /// Subtotal
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Subtotal", style: Theme.of(context).textTheme.bodyMedium),
            Text("\$256.6", style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
        const SizedBox(height: YSizes.spaceBtwItmes / 2),

        /// Subtotal
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Shipping Fee", style: Theme.of(context).textTheme.bodyMedium),
            Text("\$6.6", style: Theme.of(context).textTheme.labelLarge),
          ],
        ),
        const SizedBox(height: YSizes.spaceBtwItmes / 2),

        /// Subtotal
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Tax Fee", style: Theme.of(context).textTheme.bodyMedium),
            Text("\$6.6", style: Theme.of(context).textTheme.labelLarge),
          ],
        ),
        const SizedBox(height: YSizes.spaceBtwItmes / 2),

        /// Subtotal
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Order Total", style: Theme.of(context).textTheme.bodyMedium),
            Text("\$256.6", style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ],
    );
  }
}
