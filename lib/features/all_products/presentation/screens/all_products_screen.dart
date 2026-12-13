import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/empty_state/empty_state.dart';
import 'package:yas_martix/core/common/widgets/products/sortable/sortable_products.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_model.dart';

/// Route arguments for [AllProductsScreen].
class AllProductsArgs {
  final String title;
  final List<ProductModel> products;

  const AllProductsArgs({required this.title, required this.products});
}

class AllProductsScreen extends StatelessWidget {
  final AllProductsArgs args;

  const AllProductsScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// Appbar
      appBar: CustomAppBar(showBackArrow: true, title: Text(args.title)),

      /// Body
      body: args.products.isEmpty
          ? const EmptyState(
              icon: Iconsax.box,
              title: "No products yet",
              subTitle: "Products added to this list will show here.",
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(YSizes.defaultSpace),
                child: SortableProducts(products: args.products),
              ),
            ),
    );
  }
}
