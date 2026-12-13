import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/containers/search_container.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';
import 'package:yas_martix/features/store/presentation/widgets/featured_brands_grid.dart';

/// Search bar and featured brands at the top of the Store tab.
class StoreHeader extends StatelessWidget {
  final CatalogLoaded catalog;

  const StoreHeader({super.key, required this.catalog});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(YSizes.defaultSpace),
      child: ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          /// Search Bar
          const SizedBox(height: YSizes.spaceBtwItems),
          SearchContainer(
            text: "Search in Store",
            onTap: () =>
                YHelperFunctions.navigateToScreen(context, AppRoutes.search),
            showBackground: false,
            padding: EdgeInsetsGeometry.zero,
          ),
          const SizedBox(height: YSizes.spaceBtwSections),

          /// Featured Brands
          SectionHeading(
            title: "Featured Brands",
            onPressed: () =>
                YHelperFunctions.navigateToScreen(context, AppRoutes.allBrands),
          ),
          const SizedBox(height: YSizes.spaceBtwItems / 1.5),
          FeaturedBrandsGrid(catalog: catalog),
        ],
      ),
    );
  }
}
