import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/images/rounded_image.dart';
import 'package:yas_martix/core/common/widgets/layouts/catalog_builder.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/category_model.dart';
import 'package:yas_martix/features/sub_category/presentation/widgets/brand_products_row.dart';

/// A category page: a banner, then one row of products per brand.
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
              final products = catalog.productsByCategory(category.id);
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
                  for (final brand in catalog.brandsInCategory(category.id))
                    BrandProductsRow(
                      title: brand.name,
                      products: products
                          .where((product) => product.brandId == brand.id)
                          .toList(),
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
