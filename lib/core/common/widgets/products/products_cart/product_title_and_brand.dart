import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/texts/brand_title_with_verify_icon.dart';
import 'package:yas_martix/core/common/widgets/texts/product_title_text.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/brand_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';

/// Product name and its brand with the verified icon.
/// Shared by the vertical and horizontal product cards.
class ProductTitleAndBrand extends StatelessWidget {
  final ProductModel product;
  final BrandModel? brand;

  const ProductTitleAndBrand({super.key, required this.product, this.brand});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProductTitleText(title: product.title, smallSize: true),
        const SizedBox(height: YSizes.spaceBtwItems / 2),
        BrandTitleWithVerifyIcon(title: brand?.name ?? ""),
      ],
    );
  }
}
