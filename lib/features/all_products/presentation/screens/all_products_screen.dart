import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/products/sortable/sortable_products.dart';
import 'package:yas_martix/core/constants/sizes.dart';

class AllProductsScreen extends StatelessWidget {
  const AllProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// Appbar
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text("Popualar Products"),
      ),

      /// Body
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(YSizes.defaultSpace),
          child: const SortableProducts(),
        ),
      ),
    );
  }
}
