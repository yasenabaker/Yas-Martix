import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/common/widgets/images/circular_image.dart';
import 'package:yas_martix/core/common/widgets/texts/brand_title_with_verify_icon.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

class BrandCart extends StatelessWidget {
  final BrandModel brand;
  final int productsCount;
  final VoidCallback? onTap;
  final bool showBorder;

  const BrandCart({
    super.key,
    required this.brand,
    required this.productsCount,
    this.onTap,
    required this.showBorder,
  });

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
                imageURL: brand.image,
                fit: BoxFit.contain,
                backgroundColor: Colors.transparent,
                overlayColor: isDarkMode ? YAppColors.white : YAppColors.black,
              ),
            ),
            const SizedBox(width: YSizes.spaceBtwItems / 2),

            /// -- Text
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BrandTitleWithVerifyIcon(
                    title: brand.name,
                    brandTextSize: TextSizes.large,
                  ),
                  Text(
                    "$productsCount ${productsCount == 1 ? "product" : "products"}",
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
