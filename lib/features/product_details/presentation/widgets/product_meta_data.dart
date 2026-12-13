import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_brand_row.dart';
import 'package:yas_martix/core/common/widgets/products/sale_tag.dart';
import 'package:yas_martix/core/common/widgets/texts/product_price_text.dart';
import 'package:yas_martix/core/common/widgets/texts/product_title_text.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';

class ProductMetaData extends StatelessWidget {
  final ProductModel product;

  const ProductMetaData({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final brand = context.read<CatalogCubit>().brandOf(product);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Price & Sale Price
        Row(
          children: [
            if (product.isOnSale) ...[
              SaleTag(percentage: product.discountPercentage),
              const SizedBox(width: YSizes.spaceBtwItems),
              Text(
                "\$${product.price.toStringAsFixed(0)}",
                style: Theme.of(context).textTheme.titleSmall!.apply(
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              const SizedBox(width: YSizes.spaceBtwItems),
            ],
            ProductPriceText(
              price: product.finalPrice.toStringAsFixed(0),
              isLarge: true,
            ),
          ],
        ),
        const SizedBox(height: YSizes.spaceBtwItems / 1.5),

        /// Title
        ProductTitleText(title: product.title),
        const SizedBox(height: YSizes.spaceBtwItems / 1.5),

        /// Stock Status
        Row(
          children: [
            const ProductTitleText(title: "Status"),
            const SizedBox(width: YSizes.spaceBtwItems),
            Text(
              product.inStock ? "In Stock (${product.stock})" : "Out of Stock",
              style: Theme.of(context).textTheme.titleMedium!.apply(
                color: product.inStock ? YAppColors.success : YAppColors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: YSizes.spaceBtwItems / 1.5),

        /// Brand
        if (brand != null) ProductBrandRow(brand: brand),
      ],
    );
  }
}
