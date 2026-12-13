import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/layouts/grid_layout.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/vertical_product_card.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';

import '../../../../core/common/widgets/brands/brand_show_case.dart';
import '../../../../core/constants/sizes.dart';

class CategoryTab extends StatelessWidget {
  final List<String> images;
  const CategoryTab({super.key, required this.images});

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.all(YSizes.defaultSpace),
          child: Column(
            children: [
              /// -- Brands
              BrandShowCase(images: images),
              const SizedBox(height: YSizes.spaceBtwItems),
              BrandShowCase(images: images),
              const SizedBox(height: YSizes.spaceBtwItems),

              /// -- Products
              SectionHeading(title: "You might like", onPressed: () {}),
              const SizedBox(height: YSizes.spaceBtwItems),

              GridLayout(
                itemCount: 4,
                itemBuilder: (_, index) => VerticalProductCard(),
              ),
              const SizedBox(height: YSizes.spaceBtwSections),
            ],
          ),
        ),
      ],
    );
  }
}
