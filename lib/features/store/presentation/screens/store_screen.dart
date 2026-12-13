import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_tab_bar.dart';
import 'package:yas_martix/core/common/widgets/brands/brand_cart.dart';
import 'package:yas_martix/core/common/widgets/containers/search_container.dart';
import 'package:yas_martix/core/common/widgets/layouts/catalog_builder.dart';
import 'package:yas_martix/core/common/widgets/layouts/grid_layout.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/cart_menu_icon.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/store/presentation/widgets/category_tab.dart';

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return CatalogBuilder(
      builder: (context, catalog) {
        final categories = catalog.categories;
        final featuredBrands = catalog.featuredBrands.take(4).toList();

        return DefaultTabController(
          length: categories.length,
          child: Scaffold(
            /// App Bar
            appBar: CustomAppBar(
              title: Text(
                "Store",
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              actions: const [CartCounterIcon()],
            ),

            body: NestedScrollView(
              headerSliverBuilder: (_, innerBoxIsScrolled) {
                return [
                  SliverAppBar(
                    automaticallyImplyLeading: false,
                    pinned: true,
                    floating: true,
                    backgroundColor: isDarkMode
                        ? YAppColors.black
                        : YAppColors.white,
                    expandedHeight: 440,

                    flexibleSpace: Padding(
                      padding: const EdgeInsets.all(YSizes.defaultSpace),
                      child: ListView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          /// Search Bar
                          const SizedBox(height: YSizes.spaceBtwItems),
                          SearchContainer(
                            text: "Search in Store",
                            onTap: () => YHelperFunctions.navigateToScreen(
                              context,
                              AppRoutes.search,
                            ),
                            showBackground: false,
                            padding: EdgeInsetsGeometry.zero,
                          ),
                          const SizedBox(height: YSizes.spaceBtwSections),

                          /// Featured Brands
                          SectionHeading(
                            title: "Featured Brands",
                            onPressed: () => YHelperFunctions.navigateToScreen(
                              context,
                              AppRoutes.allBrands,
                            ),
                          ),
                          const SizedBox(height: YSizes.spaceBtwItems / 1.5),

                          /// Brands
                          GridLayout(
                            itemCount: featuredBrands.length,
                            mainAxisExtent: 80,
                            itemBuilder: (_, index) {
                              final brand = featuredBrands[index];
                              return BrandCart(
                                brand: brand,
                                productsCount: catalog
                                    .productsByBrand(brand.id)
                                    .length,
                                showBorder: true,
                                onTap: () => YHelperFunctions.navigateToScreen(
                                  context,
                                  AppRoutes.brandProducts,
                                  arguments: brand,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    /// Tabs
                    bottom: CustomTabBar(
                      tabs: categories
                          .map((category) => Tab(child: Text(category.name)))
                          .toList(),
                    ),
                  ),
                ];
              },

              /// Body
              body: TabBarView(
                children: categories
                    .map((category) => CategoryTab(category: category))
                    .toList(),
              ),
            ),
          ),
        );
      },
    );
  }
}
