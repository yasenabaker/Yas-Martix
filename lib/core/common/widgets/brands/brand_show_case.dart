import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/brands/brand_cart.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

/// A brand with up to three of its product images.
class BrandShowCase extends StatelessWidget {
  final BrandModel brand;
  final List<ProductModel> products;

  const BrandShowCase({super.key, required this.brand, required this.products});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);
    void openBrand() => YHelperFunctions.navigateToScreen(
      context,
      AppRoutes.brandProducts,
      arguments: brand,
    );

    return GestureDetector(
      onTap: openBrand,
      child: RoundedContainer(
        showBorder: true,
        borderColor: YAppColors.darkGrey,
        backgroundColor: Colors.transparent,
        margin: const EdgeInsets.only(bottom: YSizes.spaceBtwItems),
        padding: const EdgeInsets.all(YSizes.md),
        child: Column(
          children: [
            /// Brand with products count
            BrandCart(
              brand: brand,
              productsCount: products.length,
              showBorder: false,
              onTap: openBrand,
            ),

            /// Up to 3 product images
            Row(
              children: products
                  .take(3)
                  .map(
                    (product) => brandToProductImageWidget(
                      product.thumbnail,
                      isDarkMode,
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget brandToProductImageWidget(String image, bool isDarkMode) {
    return Expanded(
      child: RoundedContainer(
        height: 100,
        backgroundColor: isDarkMode ? YAppColors.darkerGrey : YAppColors.light,
        margin: const EdgeInsets.only(left: YSizes.sm),
        padding: const EdgeInsets.all(YSizes.md),
        child: Image(image: AssetImage(image), fit: BoxFit.contain),
      ),
    );
  }
}
