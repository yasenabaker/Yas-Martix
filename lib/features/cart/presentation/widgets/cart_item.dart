import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

import '../../../../core/common/widgets/products/cart/product_quantity_with_add_remove_button.dart';
import '../../../../core/common/widgets/images/rounded_image.dart';
import '../../../../core/common/widgets/texts/brand_title_with_verify_icon.dart';
import '../../../../core/common/widgets/texts/product_price_text.dart';
import '../../../../core/common/widgets/texts/product_title_text.dart';

class CartItem extends StatelessWidget {
  final bool showAddRemoveButton;
  const CartItem({super.key, this.showAddRemoveButton = true});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    /// Items in Cart
    return Row(
      children: [
        /// Image
        RoundedImage(
          imageURL: YImageStrings.productImage22,
          width: showAddRemoveButton ? 80 : 60,
          height: showAddRemoveButton ? 105 : 70,
          padding: const EdgeInsets.all(YSizes.sm),
          backgroundColor: isDarkMode
              ? YAppColors.darkerGrey
              : YAppColors.light,
        ),
        const SizedBox(width: YSizes.spaceBtwItmes),

        /// Title, Price & Size
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BrandTitleWithVerifyIcon(title: "Nike"),
              Flexible(
                child: const ProductTitleText(
                  title: "Black Sports Shose",
                  maxLines: 1,
                ),
              ),

              /// Attributes
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "Color: ",
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: YAppColors.darkGrey,
                      ),
                    ),
                    TextSpan(
                      text: "Green",
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              if (showAddRemoveButton)
                const SizedBox(height: YSizes.spaceBtwItmes),

              /// Add Remove Button
              if (showAddRemoveButton)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        /// Add Remove Button
                        const ProductQuantityWithAddRemoveButton(),
                      ],
                    ),
                    const ProductPriceText(price: "256"),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
