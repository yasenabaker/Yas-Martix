import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/brands/brand_cart.dart';
import 'package:yas_martix/core/common/widgets/layouts/grid_layout.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

class AllBrandsScreen extends StatelessWidget {
  const AllBrandsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// Appbar
      appBar: CustomAppBar(title: Text("All Brands"), showBackArrow: true),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(YSizes.defaultSpace),
          child: Column(
            children: [
              /// Heading
              const SectionHeading(title: "Brands", showSectionButton: false),
              const SizedBox(height: YSizes.spaceBtwItems),

              /// Brands List
              GridLayout(
                itemCount: 10,
                mainAxisExtent: 80,
                itemBuilder: (_, index) => BrandCart(
                  showBorder: true,
                  onTap: () => YHelperFunctions.navigateToScreen(
                    context,
                    AppRoutes.brandProducts,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
