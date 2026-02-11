import 'package:flutter/material.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

import '../../../constants/app_colors.dart';
import '../../../constants/enums.dart';
import '../../../constants/image_strings.dart';
import '../../../constants/sizes.dart';
import '../containers/rounded_container.dart';
import '../images/circular_image.dart';
import '../texts/brand_title_with_verify_icon.dart';

class BrandCart extends StatelessWidget {
  final VoidCallback? onTap;
  final bool showBorder;

  const BrandCart({super.key, this.onTap, required this.showBorder});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return GestureDetector(
      onTap: onTap,
      child: RoundedContainer(
        padding: const EdgeInsets.all(YSizes.sm),
        showBorder: showBorder,
        backgroundColor: Colors.transparent,
        child: Row(
          children: [
            /// Icon
            Flexible(
              child: CircularImage(
                imageURL: YImageStrings.clothIcon,
                backgroundColor: Colors.transparent,
                overlayColor: isDarkMode ? YAppColors.white : YAppColors.black,
              ),
            ),

            /// -- Text
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BrandTitleWithVerifyIcon(
                    title: "Nike",
                    brandTextSize: TextSizes.large,
                  ),
                  Text(
                    "243 products",
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
