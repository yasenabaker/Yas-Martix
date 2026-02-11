import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/sizes.dart';

class BillingAddressSection extends StatelessWidget {
  const BillingAddressSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Address
        SectionHeading(
          title: "Shipping Address",
          buttonTitle: "Change",
          onPressed: () {},
        ),
        Text("Coding With T", style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: YSizes.spaceBtwItmes / 2),

        Row(
          children: [
            Icon(Icons.phone, color: Colors.grey, size: 16),
            const SizedBox(width: YSizes.spaceBtwItmes),
            Text(
              "+92-317-2467372",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        const SizedBox(height: YSizes.spaceBtwItmes / 2),
        Row(
          children: [
            Icon(Icons.location_history, color: Colors.grey, size: 16),
            const SizedBox(width: YSizes.spaceBtwItmes),
            Text(
              "South Limam, Mine 52636, USA",
              style: Theme.of(context).textTheme.bodyMedium,
              softWrap: true,
            ),
          ],
        ),
      ],
    );
  }
}
