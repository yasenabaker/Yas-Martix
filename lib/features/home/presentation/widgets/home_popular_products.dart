import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/layouts/catalog_builder.dart';
import 'package:yas_martix/core/common/widgets/layouts/grid_layout.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/vertical_product_card.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/all_products/presentation/screens/all_products_screen.dart';

/// "Popular Products" heading and the grid of featured products.
class HomePopularProducts extends StatelessWidget {
  const HomePopularProducts({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return CatalogBuilder(
      builder: (context, catalog) {
        final featured = catalog.featuredProducts;
        return Column(
          children: [
            /// Heading
            SectionHeading(
              title: "Popular Products",
              onPressed: () => YHelperFunctions.navigateToScreen(
                context,
                AppRoutes.allProducts,
                arguments: AllProductsArgs(
                  title: "All Products",
                  products: catalog.products,
                ),
              ),
              textColor: isDarkMode ? YAppColors.white : YAppColors.black,
            ),
            const SizedBox(height: YSizes.spaceBtwSections),

            /// Products
            GridLayout(
              itemCount: featured.length,
              itemBuilder: (_, index) =>
                  VerticalProductCard(product: featured[index]),
            ),
          ],
        );
      },
    );
  }
}
