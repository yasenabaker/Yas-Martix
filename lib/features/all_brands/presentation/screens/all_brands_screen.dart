import 'package:flutter/material.dart';
import 'package:yas_martix/core/navigation/app_navigator.dart';
import 'package:yas_martix/core/common/widgets/layouts/page_body.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/brands/brand_cart.dart';
import 'package:yas_martix/core/common/widgets/layouts/catalog_builder.dart';
import 'package:yas_martix/core/common/widgets/layouts/grid_layout.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/sizes.dart';

class AllBrandsScreen extends StatelessWidget {
  const AllBrandsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// Appbar
      appBar: const CustomAppBar(
        title: Text("All Brands"),
        showBackArrow: true,
      ),

      body: PageBody(
        child: Column(
          children: [
            /// Heading
            const SectionHeading(title: "Brands", showSectionButton: false),
            const SizedBox(height: YSizes.spaceBtwItems),

            /// Brands List
            CatalogBuilder(
              builder: (context, catalog) => GridLayout(
                itemCount: catalog.brands.length,
                mainAxisExtent: 80,
                textHeight: 40,
                minItemWidth: 180,
                itemBuilder: (_, index) {
                  final brand = catalog.brands[index];
                  return BrandCart(
                    brand: brand,
                    productsCount: catalog.productsByBrand(brand.id).length,
                    showBorder: true,
                    onTap: () => AppNavigator.openBrand(context, brand),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
