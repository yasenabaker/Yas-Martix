import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

import '../../icons/circular_icon.dart';

class ProductQuantityWithAddRemoveButton extends StatelessWidget {
  const ProductQuantityWithAddRemoveButton({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularIcon(
          icon: Iconsax.minus,
          width: 32,
          height: 32,
          iconColor: isDarkMode ? YAppColors.white : YAppColors.black,
          size: YSizes.md,
          backgroundColor: isDarkMode
              ? YAppColors.darkerGrey
              : YAppColors.light,
        ),
        const SizedBox(width: YSizes.spaceBtwItems),
        Text("2", style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(width: YSizes.spaceBtwItems),

        const CircularIcon(
          icon: Iconsax.add,
          width: 32,
          height: 32,
          iconColor: YAppColors.white,
          size: YSizes.md,
          backgroundColor: YAppColors.primary,
        ),
      ],
    );
  }
}
