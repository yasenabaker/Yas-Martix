import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_tab_bar.dart';
import 'package:yas_martix/core/common/widgets/layouts/catalog_builder.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/cart_menu_icon.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/features/store/presentation/widgets/category_tab.dart';
import 'package:yas_martix/features/store/presentation/widgets/store_header.dart';

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return CatalogBuilder(
      builder: (context, catalog) {
        final categories = catalog.categories;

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
              headerSliverBuilder: (_, innerBoxIsScrolled) => [
                SliverAppBar(
                  automaticallyImplyLeading: false,
                  pinned: true,
                  floating: true,
                  backgroundColor: isDarkMode
                      ? YAppColors.black
                      : YAppColors.white,
                  expandedHeight: 440,

                  /// Search & Featured Brands
                  flexibleSpace: StoreHeader(catalog: catalog),

                  /// Category Tabs
                  bottom: CustomTabBar(
                    tabs: categories
                        .map((category) => Tab(child: Text(category.name)))
                        .toList(),
                  ),
                ),
              ],

              /// One tab per category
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
