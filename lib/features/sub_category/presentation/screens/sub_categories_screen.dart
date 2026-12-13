import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/images/rounded_image.dart';
import 'package:yas_martix/core/common/widgets/layouts/catalog_builder.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/horizontal_product_card.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/all_products/presentation/screens/all_products_screen.dart';

/// A category page: a banner, then one horizontal row of products per brand.
class SubCategoriesScreen extends StatelessWidget {
  final CategoryModel category;

  const SubCategoriesScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// Appbar
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(
          category.name,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),

      /// Body
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(YSizes.defaultSpace),
          child: CatalogBuilder(
            builder: (context, catalog) {
              final brands = catalog.brandsInCategory(category.id);
              final categoryProducts = catalog.productsByCategory(category.id);
              return Column(
                children: [
                  /// Banner
                  RoundedImage(
                    imageURL: category.banner,
                    applyImageRadius: true,
                    width: double.infinity,
                  ),
                  const SizedBox(height: YSizes.spaceBtwSections),

                  /// One row per brand
                  for (final brand in brands)
                    Builder(
                      builder: (context) {
                        final products = categoryProducts
                            .where((product) => product.brandId == brand.id)
                            .toList();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// Heading
                            SectionHeading(
                              title: brand.name,
                              onPressed: () =>
                                  YHelperFunctions.navigateToScreen(
                                    context,
                                    AppRoutes.allProducts,
                                    arguments: AllProductsArgs(
                                      title: "${brand.name} · ${category.name}",
                                      products: products,
                                    ),
                                  ),
                            ),
                            const SizedBox(height: YSizes.spaceBtwItems / 2),

                            /// Horizontal Product Cards
                            SizedBox(
                              height: 120,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: products.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: YSizes.spaceBtwItems),
                                itemBuilder: (_, index) =>
                                    HorizontalProductCard(
                                      product: products[index],
                                    ),
                              ),
                            ),
                            const SizedBox(height: YSizes.spaceBtwSections),
                          ],
                        );
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
