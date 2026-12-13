import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

import '../../../../core/common/widgets/containers/rounded_container.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return RoundedContainer(
      showBorder: true,
      padding: const EdgeInsets.all(YSizes.md),
      backgroundColor: isDarkMode ? YAppColors.dark : YAppColors.light,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// -- Row 1
          Row(
            children: [
              ///1- Icon
              const Icon(Iconsax.ship),
              const SizedBox(width: YSizes.spaceBtwItems / 2),

              ///2- Status & Date
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Processing",
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        color: YAppColors.primary,
                      ),
                    ),
                    Text(
                      "10 Nov 2026",
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),

              /// 3- Icon
              IconButton(
                onPressed: () {},
                icon: Icon(Iconsax.arrow_right_34, size: YSizes.iconSm),
              ),
            ],
          ),
          const SizedBox(height: YSizes.spaceBtwItems),

          /// Row 2
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    ///1- Icon
                    const Icon(Iconsax.tag),
                    const SizedBox(width: YSizes.spaceBtwItems / 2),

                    ///2- Status & Date
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Order",
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          Text(
                            "[#43562]",
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Row(
                  children: [
                    ///1- Icon
                    const Icon(Iconsax.calendar),
                    const SizedBox(width: YSizes.spaceBtwItems / 2),

                    ///2- Status & Date
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Shipping Date",
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          Text(
                            "03 Nov 2026",
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
