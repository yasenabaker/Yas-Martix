import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/brands/brand_cart.dart';
import 'package:yas_martix/core/common/widgets/layouts/catalog_builder.dart';
import 'package:yas_martix/core/common/widgets/products/sortable/sortable_products.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';

class BrandProductsScreen extends StatelessWidget {
  final BrandModel brand;

  const BrandProductsScreen({super.key, required this.brand});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// Appbar
      appBar: CustomAppBar(title: Text(brand.name), showBackArrow: true),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(YSizes.defaultSpace),
          child: CatalogBuilder(
            builder: (context, catalog) {
              final products = catalog.productsByBrand(brand.id);
              return Column(
                children: [
                  /// Brand Details
                  BrandCart(
                    brand: brand,
                    productsCount: products.length,
                    showBorder: true,
                  ),
                  const SizedBox(height: YSizes.spaceBtwSections),

                  /// Brand Products
                  SortableProducts(products: products),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
