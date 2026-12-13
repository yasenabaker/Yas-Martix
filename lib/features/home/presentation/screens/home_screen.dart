import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/containers/primary_header_container.dart';
import 'package:yas_martix/core/common/widgets/containers/search_container.dart';
import 'package:yas_martix/core/common/widgets/layouts/catalog_builder.dart';
import 'package:yas_martix/core/common/widgets/layouts/grid_layout.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/vertical_product_card.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/all_products/presentation/screens/all_products_screen.dart';
import 'package:yas_martix/features/home/presentation/widgets/home_app_bar.dart';
import 'package:yas_martix/features/home/presentation/widgets/home_categories.dart';
import 'package:yas_martix/features/home/presentation/widgets/promo_slider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            /// Header Section
            PrimaryHeaderContainer(
              child: Column(
                children: [
                  /// -- App Bar
                  const HomeAppBar(),
                  const SizedBox(height: YSizes.spaceBtwSections),

                  /// -- Search Bar
                  SearchContainer(
                    text: "Search in Store",
                    onTap: () => YHelperFunctions.navigateToScreen(
                      context,
                      AppRoutes.search,
                    ),
                  ),
                  const SizedBox(height: YSizes.spaceBtwSections),

                  /// -- Categories
                  Padding(
                    padding: EdgeInsets.only(left: YSizes.defaultSpace),
                    child: Column(
                      children: [
                        /// -- Heading
                        const SectionHeading(
                          title: "Popular Categories",
                          showSectionButton: false,
                          textColor: YAppColors.white,
                        ),
                        const SizedBox(height: YSizes.spaceBtwItems),

                        /// -- Categories
                        const HomeCategories(),
                        const SizedBox(height: YSizes.spaceBtwSections),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            /// Body Section
            Padding(
              padding: const EdgeInsets.all(YSizes.defaultSpace),
              child: Column(
                children: [
                  /// Slider
                  const PromoSlider(
                    banners: [
                      YImageStrings.promoBanner1,
                      YImageStrings.promoBanner2,
                      YImageStrings.promoBanner3,
                    ],
                  ),
                  const SizedBox(height: YSizes.spaceBtwSections),

                  /// Heading
                  CatalogBuilder(
                    builder: (context, catalog) {
                      final featured = catalog.featuredProducts;
                      return Column(
                        children: [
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
                            showSectionButton: true,
                            textColor: isDarkMode
                                ? YAppColors.white
                                : YAppColors.black,
                          ),
                          const SizedBox(height: YSizes.spaceBtwSections),

                          /// Popular Products
                          GridLayout(
                            itemCount: featured.length,
                            itemBuilder: (_, index) =>
                                VerticalProductCard(product: featured[index]),
                          ),
                        ],
                      );
                    },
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
