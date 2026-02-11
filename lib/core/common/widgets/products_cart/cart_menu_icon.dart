import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

import '../../../constants/app_colors.dart';

class CartCounterIcon extends StatelessWidget {
  final Color? iconColor;
  final VoidCallback onPressed;

  const CartCounterIcon({super.key, this.iconColor, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return Stack(
      children: [
        IconButton(
          onPressed: onPressed,
          icon: Icon(
            Iconsax.shopping_bag,
            color:
                iconColor ?? (isDarkMode ? YAppColors.white : YAppColors.black),
          ),
        ),
        Positioned(
          right: 0,
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: iconColor != null
                  ? YAppColors.black
                  : isDarkMode
                  ? YAppColors.white
                  : YAppColors.black,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Center(
              child: Text(
                "2",
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                  color: iconColor != null
                      ? YAppColors.white
                      : isDarkMode
                      ? YAppColors.black
                      : YAppColors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
