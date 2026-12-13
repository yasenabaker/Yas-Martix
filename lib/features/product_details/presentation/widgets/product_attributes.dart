import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/common/widgets/texts/product_price_text.dart';
import 'package:yas_martix/core/common/widgets/texts/product_title_text.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_choice_chip.dart';

class ProductAttributes extends StatelessWidget {
  const ProductAttributes({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return Column(
      children: [
        /// Selected Attribute Price & Description
        RoundedContainer(
          padding: const EdgeInsets.all(YSizes.md),
          backgroundColor: isDarkMode ? YAppColors.darkerGrey : YAppColors.grey,
          child: Column(
            children: [
              /// Title, Price and Stock Status
              Row(
                children: [
                  const SectionHeading(
                    title: "Variation",
                    showSectionButton: false,
                  ),
                  const SizedBox(width: YSizes.spaceBtwItems),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const ProductTitleText(
                            title: "Price : ",
                            smallSize: true,
                          ),

                          /// Actual Price
                          Text(
                            "\$25",
                            style: Theme.of(context).textTheme.titleSmall!
                                .apply(decoration: TextDecoration.lineThrough),
                          ),
                          const SizedBox(width: YSizes.spaceBtwItems),

                          /// Sale Price
                          ProductPriceText(price: "20"),
                        ],
                      ),

                      /// Stock
                      Row(
                        children: [
                          const ProductTitleText(
                            title: "Stock : ",
                            smallSize: true,
                          ),
                          Text(
                            "In Stock",
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),

              /// Description
              const ProductTitleText(
                title:
                    "This is the description of the product and it can go upto max 4 lines",
                smallSize: true,
                maxLines: 4,
              ),
            ],
          ),
        ),
        const SizedBox(height: YSizes.spaceBtwItems),

        /// Attributes
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              runSpacing: 8,
              children: [
                const SectionHeading(title: "Colors", showSectionButton: false),
                const SizedBox(height: YSizes.spaceBtwItems / 2),
                ProductChoiceChip(
                  text: "Green",
                  selected: true,
                  onSelected: (value) {},
                ),
                ProductChoiceChip(
                  text: "Blue",
                  selected: false,
                  onSelected: (value) {},
                ),
                ProductChoiceChip(
                  text: "Yellow",
                  selected: false,
                  onSelected: (value) {},
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: YSizes.spaceBtwItems),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              runSpacing: 8,
              children: [
                const SectionHeading(title: "Size", showSectionButton: false),
                const SizedBox(height: YSizes.spaceBtwItems / 2),
                ProductChoiceChip(
                  text: "EU 34",
                  selected: true,
                  onSelected: (value) {},
                ),
                ProductChoiceChip(
                  text: "EU 35",
                  selected: false,
                  onSelected: (value) {},
                ),
                ProductChoiceChip(
                  text: "EU 36",
                  selected: false,
                  onSelected: (value) {},
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
