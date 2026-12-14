import 'package:flutter/material.dart';
import 'package:yas_martix/core/extensions/responsive_extension.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/horizontal_product_card.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/all_products/presentation/screens/all_products_screen.dart';

/// A heading and a horizontal list of products (one brand in a category).
class BrandProductsRow extends StatelessWidget {
  final String title;
  final List<ProductModel> products;

  const BrandProductsRow({
    super.key,
    required this.title,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Heading
        SectionHeading(
          title: title,
          onPressed: () => YHelperFunctions.navigateToScreen(
            context,
            AppRoutes.allProducts,
            arguments: AllProductsArgs(title: title, products: products),
          ),
        ),
        const SizedBox(height: YSizes.spaceBtwItems / 2),

        /// Horizontal Product Cards
        SizedBox(
          height: context.textAwareHeight(fixed: 40, text: 80),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: YSizes.spaceBtwItems),
            itemBuilder: (_, index) =>
                HorizontalProductCard(product: products[index]),
          ),
        ),
        const SizedBox(height: YSizes.spaceBtwSections),
      ],
    );
  }
}
