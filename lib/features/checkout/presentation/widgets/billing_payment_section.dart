import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

import '../../../../core/common/widgets/texts/section_heading.dart';

class BillingPaymentSection extends StatelessWidget {
  const BillingPaymentSection({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return Column(
      children: [
        /// Payment Method
        SectionHeading(
          title: "Payment Method",
          buttonTitle: "Change",
          onPressed: () {},
        ),
        const SizedBox(height: YSizes.spaceBtwItems / 2),

        Row(
          children: [
            RoundedContainer(
              width: 60,
              height: 35,
              backgroundColor: isDarkMode ? YAppColors.light : YAppColors.white,
              padding: const EdgeInsets.all(YSizes.sm),
              child: const Image(
                image: AssetImage(YImageStrings.paypal),
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: YSizes.spaceBtwItems / 2),
            Text("Paypal", style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ],
    );
  }
}
