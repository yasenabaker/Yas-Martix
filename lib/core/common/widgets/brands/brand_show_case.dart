import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../constants/sizes.dart';
import '../../../helpers/helper_functions.dart';
import '../containers/rounded_container.dart';
import 'brand_cart.dart';

class BrandShowCase extends StatelessWidget {
  final List<String> images;

  const BrandShowCase({super.key, required this.images});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return RoundedContainer(
      showBorder: true,
      borderColor: YAppColors.darkGrey,
      backgroundColor: Colors.transparent,
      margin: const EdgeInsets.only(bottom: YSizes.spaceBtwItems),
      padding: const EdgeInsets.all(YSizes.md),
      child: Column(
        children: [
          /// Brands with products count
          const BrandCart(showBorder: false),

          /// Brand taq with 3 product images
          Row(
            children: images
                .map((image) => brandToProductImageWidget(image, isDarkMode))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget brandToProductImageWidget(String image, bool isDarkMode) {
    return Expanded(
      child: RoundedContainer(
        height: 100,
        backgroundColor: isDarkMode ? YAppColors.darkerGrey : YAppColors.white,
        margin: const EdgeInsets.only(left: YSizes.sm),
        padding: const EdgeInsets.all(YSizes.md),
        child: Image(image: AssetImage(image), fit: BoxFit.contain),
      ),
    );
  }
}