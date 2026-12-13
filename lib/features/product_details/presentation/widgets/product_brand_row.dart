import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/images/circular_image.dart';
import 'package:yas_martix/core/common/widgets/texts/brand_title_with_verify_icon.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

/// Brand logo and name; opens the brand page.
class ProductBrandRow extends StatelessWidget {
  final BrandModel brand;

  const ProductBrandRow({super.key, required this.brand});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return GestureDetector(
      onTap: () => YHelperFunctions.navigateToScreen(
        context,
        AppRoutes.brandProducts,
        arguments: brand,
      ),
      child: Row(
        children: [
          CircularImage(
            imageURL: brand.image,
            width: 32,
            height: 32,
            fit: BoxFit.contain,
            overlayColor: isDarkMode ? YAppColors.white : YAppColors.black,
          ),
          Expanded(
            child: BrandTitleWithVerifyIcon(
              title: brand.name,
              brandTextSize: TextSizes.medium,
              textAlign: TextAlign.start,
            ),
          ),
        ],
      ),
    );
  }
}
