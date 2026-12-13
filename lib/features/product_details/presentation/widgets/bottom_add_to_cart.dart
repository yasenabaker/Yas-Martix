import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/icons/circular_icon.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

class BottomAddToCart extends StatelessWidget {
  const BottomAddToCart({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: YSizes.defaultSpace,
        vertical: YSizes.defaultSpace / 2,
      ),
      decoration: BoxDecoration(
        color: isDarkMode ? YAppColors.darkerGrey : YAppColors.light,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(YSizes.cardRadiusLg),
          topRight: Radius.circular(YSizes.cardRadiusLg),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircularIcon(
                icon: Iconsax.minus,
                backgroundColor: YAppColors.darkGrey,
                width: 40,
                height: 40,
                iconColor: YAppColors.white,
              ),
              const SizedBox(width: YSizes.spaceBtwItems),
              Text("2", style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(width: YSizes.spaceBtwItems),
              CircularIcon(
                icon: Iconsax.add,
                backgroundColor: YAppColors.black,
                width: 40,
                height: 40,
                iconColor: YAppColors.white,
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(YSizes.md),
              backgroundColor: YAppColors.black,
              side: const BorderSide(color: YAppColors.black),
            ),
            child: Text("Add To Cart"),
          ),
        ],
      ),
    );
  }
}
