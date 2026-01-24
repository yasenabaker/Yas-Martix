import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/styles/shadows.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/common/widgets/icons/circular_icon.dart';
import 'package:yas_martix/core/common/widgets/images/rounded_image.dart';
import 'package:yas_martix/core/common/widgets/texts/product_price_text.dart';
import 'package:yas_martix/core/common/widgets/texts/product_title_text.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

class VerticalProductCard extends StatelessWidget {
  const VerticalProductCard({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 180,
        padding: EdgeInsets.all(1),
        decoration: BoxDecoration(
          boxShadow: [ShadowStyle.verticalProductShadow],
          borderRadius: BorderRadius.circular(YSizes.productImageRadius),
          color: isDarkMode ? YAppColors.darkerGrey : YAppColors.white,
        ),

        child: Column(
          children: [
            /// Thumbnail, wishlist button, discount taq
            RoundedContainer(
              padding: EdgeInsets.all(YSizes.sm),
              backgroundColor: isDarkMode ? YAppColors.dark : YAppColors.light,
              child: Stack(
                children: [
                  /// Thumbnail
                  const RoundedImage(
                    height: 150,
                    imageURL: YImageStrings.productImage1,
                    applyImageRadius: true,
                  ),

                  /// -- Sale Taq
                  Positioned(
                    top: 12,
                    child: RoundedContainer(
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
                  ),

                  /// -- Favorite Icon Button
                  const Positioned(
                    top: 0,
                    right: 0,
                    child: CircularIcon(
                      icon: Iconsax.heart,
                      iconColor: YAppColors.red,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: YSizes.spaceBtwItmes / 2),

            /// Details
            Padding(
              padding: EdgeInsets.all(YSizes.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ProductTitleText(
                    title: "Green Nike Air Shoes",
                    smallSize: true,
                  ),
                  const SizedBox(height: YSizes.spaceBtwItmes / 2),
                  Row(
                    children: [
                      Text(
                        "Nike",
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(width: YSizes.sm),
                      const Icon(
                        Iconsax.verify5,
                        color: YAppColors.primary,
                        size: YSizes.iconSx,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                /// Price
                Padding(
                  padding: const EdgeInsets.only(left: YSizes.sm),
                  child: const ProductPriceText(price: "35.5"),
                ),
                Container(
                  decoration: const BoxDecoration(
                    color: YAppColors.dark,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(YSizes.cardRadiusLg),
                      bottomRight: Radius.circular(YSizes.productImageRadius),
                    ),
                  ),
                  child: const SizedBox(
                    width: YSizes.iconLg * 1.2,
                    height: YSizes.iconLg * 1.2,
                    child: Center(
                      child: Icon(Iconsax.add, color: YAppColors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
