import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/common/widgets/images/rounded_image.dart';
import 'package:yas_martix/core/common/widgets/texts/brand_title_with_verify_icon.dart';
import 'package:yas_martix/core/common/widgets/texts/product_price_text.dart';
import 'package:yas_martix/core/common/widgets/texts/product_title_text.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

import '../../icons/circular_icon.dart' show CircularIcon;

class HorizentalProductCard extends StatelessWidget {
  const HorizentalProductCard({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return GestureDetector(
      onTap: () => YHelperFunctions.navigateToScreen(context, AppRoutes.productDetails),
      child: Container(
        width: 310,
        padding: EdgeInsets.all(1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(YSizes.productImageRadius),
          color: isDarkMode ? YAppColors.darkerGrey : YAppColors.lightContainer,
        ),
      
        child: Row(
          children: [
            /// Thumbnail
            RoundedContainer(
              height: 120,
              padding: const EdgeInsets.all(YSizes.sm),
              backgroundColor: isDarkMode ? YAppColors.dark : YAppColors.white,
              child: Stack(
                children: [
                  /// Thumbnail Image
                  SizedBox(
                    height: 120,
                    width: 120,
                    child: const RoundedImage(
                      imageURL: YImageStrings.productImage1,
                      applyImageRadius: true,
                    ),
                  ),
      
                  /// -- Sale Taq
                  Positioned(
                    top: 12,
                    child: RoundedContainer(
                      radius: YSizes.sm,
                      backgroundColor: YAppColors.secondary.withAlpha(200),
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
                      icon: Iconsax.heart5,
                      iconColor: YAppColors.red,
                    ),
                  ),
                ],
              ),
            ),
      
            /// Details
            SizedBox(
              width: 172,
              child: Padding(
                padding: const EdgeInsets.only(top: YSizes.sm, left: YSizes.sm),
                child: Column(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const ProductTitleText(
                          title: "Green Nike have sleaver shirt",
                          smallSize: true,
                        ),
                        const SizedBox(height: YSizes.spaceBtwItmes / 2),
                        BrandTitleWithVerifyIcon(title: "Nike"),
                      ],
                    ),
      
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        /// Pricing
                        Flexible(child: const ProductPriceText(price: "215.0")),
      
                        /// Add To Cart Button
                        Container(
                          decoration: const BoxDecoration(
                            color: YAppColors.dark,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(YSizes.cardRadiusLg),
                              bottomRight: Radius.circular(
                                YSizes.productImageRadius,
                              ),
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
            ),
          ],
        ),
      ),
    );
  }
}
