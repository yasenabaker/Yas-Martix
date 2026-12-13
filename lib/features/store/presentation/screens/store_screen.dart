import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_tab_bar.dart';
import 'package:yas_martix/core/common/widgets/containers/search_container.dart';
import 'package:yas_martix/core/common/widgets/layouts/grid_layout.dart';
import 'package:yas_martix/core/common/widgets/brands/brand_cart.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/cart_menu_icon.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/store/presentation/widgets/category_tab.dart';

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        /// App Bar
        appBar: CustomAppBar(
          title: Text(
            "Store",
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          actions: [CartCounterIcon()],
        ),

        body: NestedScrollView(
          headerSliverBuilder: (_, innerBoxisScrolled) {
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
                      /// Serch Bar
                      const SizedBox(height: YSizes.spaceBtwItems),
                      SearchContainer(
                        text: "Search in Store",
                        onTap: () {},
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
                        itemCount: 4,
                        mainAxisExtent: 80,
                        itemBuilder: (_, index) {
                          return const BrandCart(showBorder: true);
                        },
                      ),
                    ],
                  ),
                ),

                /// Tabs
                bottom: const CustomTabBar(
                  tabs: [
                    Tab(child: Text("Sports")),
                    Tab(child: Text("Furniture")),
                    Tab(child: Text("Electronics")),
                    Tab(child: Text("Clothes")),
                    Tab(child: Text("Others")),
                  ],
                ),
              ),
            ];
          },

          /// Body
          body: TabBarView(
            children: [
              CategoryTab(images: images),
              CategoryTab(images: images),
              CategoryTab(images: images),
              CategoryTab(images: images),
              CategoryTab(images: images),
            ],
          ),
        ),
      ),
    );
  }
}

List<String> images = [
  YImageStrings.productImage60,
  YImageStrings.productImage61,
  YImageStrings.productImage62,
];
