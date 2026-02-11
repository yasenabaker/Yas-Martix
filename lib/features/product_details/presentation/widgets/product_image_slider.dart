import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

import '../../../../core/common/widgets/app_bar/custom_app_bar.dart';
import '../../../../core/common/widgets/curved_shapes/custom_curved_edge_widget.dart';
import '../../../../core/common/widgets/icons/circular_icon.dart';
import '../../../../core/common/widgets/images/rounded_image.dart';
import '../../../../core/constants/app_colors.dart';

class ProductImageSlider extends StatelessWidget {
  const ProductImageSlider({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return CustomCurvedEdgeWidget(
      child: Container(
        color: isDarkMode ? YAppColors.darkerGrey : YAppColors.light,
        child: Stack(
          children: [
            /// Main Large Image
            SizedBox(
              height: 400,
              child: Padding(
                padding: const EdgeInsets.all(YSizes.productImageRadius * 2),
                child: Center(
                  child: Image(image: AssetImage(YImageStrings.productImage22)),
                ),
              ),
            ),

            /// Image Slider
            Positioned(
              right: 0,
              bottom: 30,
              left: YSizes.defaultSpace,
              child: SizedBox(
                height: 80,
                child: ListView.separated(
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemBuilder: (_, index) => RoundedImage(
                    width: 80,
                    backgroundColor: isDarkMode
                        ? YAppColors.black
                        : YAppColors.white,
                    border: Border.all(color: YAppColors.primary),
                    padding: const EdgeInsets.all(YSizes.sm),
                    imageURL: YImageStrings.productImage64,
                  ),
                  separatorBuilder: (_, _) =>
                      SizedBox(width: YSizes.spaceBtwItmes),
                  itemCount: 4,
                ),
              ),
            ),

            /// Appbar Icons
            CustomAppBar(
              showBackArrow: true,
              actions: [
                CircularIcon(
                  icon: Iconsax.heart,
                  iconColor: isDarkMode ? YAppColors.white : YAppColors.black,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
