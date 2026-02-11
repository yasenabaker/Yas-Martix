import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/brands/brand_cart.dart';
import 'package:yas_martix/core/common/widgets/products/sortable/sortable_products.dart';
import 'package:yas_martix/core/constants/sizes.dart';

class BrandProductsScreen extends StatelessWidget {
  const BrandProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// Appbar
      appBar: CustomAppBar(title: Text("Nike"),),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(YSizes.defaultSpace),
          child: Column(
            children: [
              /// Brand Details
              const BrandCart(showBorder: true),
              const SizedBox(height: YSizes.spaceBtwSections,),

              /// Brand Products
              const SortableProducts(),
            ],
          ),
        ),
      ),
    );
  }
}