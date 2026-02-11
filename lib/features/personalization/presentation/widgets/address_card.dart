import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

import '../../../../core/common/widgets/containers/rounded_container.dart';

class AddressCard extends StatelessWidget {
  final bool isSelected;

  const AddressCard({super.key, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: YSizes.spaceBtwSections),
      child: RoundedContainer(
        width: double.infinity,
        showBorder: true,
        borderColor: isDarkMode ? YAppColors.darkerGrey : YAppColors.grey,
        backgroundColor: isSelected
            ? YAppColors.primary.withAlpha(100)
            : Colors.transparent,
        padding: const EdgeInsets.all(YSizes.md),
        child: Stack(
          children: [
            Positioned(
              right: 5,
              top: 0,
              child: Icon(
                isSelected ? Iconsax.tick_circle5 : null,
                color: isSelected
                    ? isDarkMode
                          ? YAppColors.white
                          : YAppColors.black
                    : null,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "John Doe",
                  style: Theme.of(context).textTheme.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: YSizes.sm / 2),
                const Text(
                  "(+123) 456 7890",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: YSizes.sm / 2),
                const Text(
                  "1400, street Queen Zainab, Mine, USA",
                  softWrap: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
