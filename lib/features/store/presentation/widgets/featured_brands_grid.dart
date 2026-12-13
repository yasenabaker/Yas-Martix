import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/brands/brand_cart.dart';
import 'package:yas_martix/core/common/widgets/layouts/grid_layout.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';

/// Up to four featured brands; each opens its brand page.
class FeaturedBrandsGrid extends StatelessWidget {
  final CatalogLoaded catalog;

  const FeaturedBrandsGrid({super.key, required this.catalog});

  @override
  Widget build(BuildContext context) {
    final brands = catalog.featuredBrands.take(4).toList();

    return GridLayout(
      itemCount: brands.length,
      mainAxisExtent: 80,
      itemBuilder: (_, index) {
        final brand = brands[index];
        return BrandCart(
          brand: brand,
          productsCount: catalog.productsByBrand(brand.id).length,
          showBorder: true,
          onTap: () => YHelperFunctions.navigateToScreen(
            context,
            AppRoutes.brandProducts,
            arguments: brand,
          ),
        );
      },
    );
  }
}
