import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/images/circular_image.dart';
import 'package:yas_martix/core/common/widgets/texts/brand_title_with_verify_icon.dart';
import 'package:yas_martix/core/common/widgets/texts/product_price_text.dart';
import 'package:yas_martix/core/common/widgets/texts/product_title_text.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

import '../../../../core/common/widgets/containers/rounded_container.dart';

class ProductMetaData extends StatelessWidget {
  const ProductMetaData({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Price & Sale Price
        Row(
          children: [
            /// Sale Taq
            RoundedContainer(
              radius: YSizes.sm,
              backgroundColor: YAppColors.secondary.withAlpha(190),
              padding: const EdgeInsets.symmetric(
                horizontal: YSizes.sm,
                vertical: YSizes.xs,
              ),
              child: Text(
                "25%",
                style: Theme.of(
                  context,
                ).textTheme.labelLarge!.apply(color: YAppColors.black),
              ),
            ),
            const SizedBox(width: YSizes.spaceBtwItems),

            /// Price
            Text(
              "\$250",
              style: Theme.of(context).textTheme.titleSmall!.apply(
                decoration: TextDecoration.lineThrough,
              ),
            ),
            const SizedBox(width: YSizes.spaceBtwItems),
            const ProductPriceText(price: "175", isLarge: true),
          ],
        ),
        const SizedBox(height: YSizes.spaceBtwItems / 1.5),

        /// Title
        ProductTitleText(title: "Green Nike Sports T-shirt"),
        const SizedBox(height: YSizes.spaceBtwItems / 1.5),

        /// Stock Status
        Row(
          children: [
            ProductTitleText(title: "Status"),
            const SizedBox(width: YSizes.spaceBtwItems),
            Text("In Stock", style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: YSizes.spaceBtwItems / 1.5),

        /// Brand
        Row(
          children: [
            CircularImage(
              imageURL: YImageStrings.shoeIcon,
              width: 32,
              height: 32,
              overlayColor: isDarkMode ? YAppColors.white : YAppColors.black,
            ),
            Expanded(
              child: const BrandTitleWithVerifyIcon(
                title: "Nike",
                brandTextSize: TextSizes.medium,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
