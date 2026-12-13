import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/brands/brand_show_case.dart';
import 'package:yas_martix/core/common/widgets/layouts/catalog_builder.dart';
import 'package:yas_martix/core/common/widgets/layouts/grid_layout.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/vertical_product_card.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/all_products/presentation/screens/all_products_screen.dart';

class CategoryTab extends StatelessWidget {
  final CategoryModel category;

  const CategoryTab({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return CatalogBuilder(
      builder: (context, catalog) {
        final products = catalog.productsByCategory(category.id);
        final brands = catalog.brandsInCategory(category.id).take(2);

        return ListView(
          padding: EdgeInsets.zero,
          children: [
            Padding(
              padding: const EdgeInsets.all(YSizes.defaultSpace),
              child: Column(
                children: [
                  /// -- Top brands in this category
                  for (final brand in brands)
                    BrandShowCase(
                      brand: brand,
                      products: products
                          .where((p) => p.brandId == brand.id)
                          .toList(),
                    ),
                  const SizedBox(height: YSizes.spaceBtwItems),

                  /// -- Products
                  SectionHeading(
                    title: "You might like",
                    onPressed: () => YHelperFunctions.navigateToScreen(
                      context,
                      AppRoutes.allProducts,
                      arguments: AllProductsArgs(
                        title: category.name,
                        products: products,
                      ),
                    ),
                  ),
                  const SizedBox(height: YSizes.spaceBtwItems),

                  GridLayout(
                    itemCount: products.length > 4 ? 4 : products.length,
                    itemBuilder: (_, index) =>
                        VerticalProductCard(product: products[index]),
                  ),
                  const SizedBox(height: YSizes.spaceBtwSections),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
