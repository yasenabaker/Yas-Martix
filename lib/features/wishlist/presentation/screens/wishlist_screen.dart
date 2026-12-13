import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/empty_state/empty_state.dart';
import 'package:yas_martix/core/common/widgets/icons/circular_icon.dart';
import 'package:yas_martix/core/common/widgets/layouts/catalog_builder.dart';
import 'package:yas_martix/core/common/widgets/layouts/grid_layout.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/vertical_product_card.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/all_products/presentation/screens/all_products_screen.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';
import 'package:yas_martix/features/wishlist/cubits/wishlist_cubit/wishlist_cubit.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  void _openAllProducts(BuildContext context) {
    final catalog = context.read<CatalogCubit>().state;
    if (catalog is! CatalogLoaded) return;
    YHelperFunctions.navigateToScreen(
      context,
      AppRoutes.allProducts,
      arguments: AllProductsArgs(
        title: "All Products",
        products: catalog.products,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// App Bar
      appBar: CustomAppBar(
        title: Text(
          "Wishlist",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        actions: [
          CircularIcon(
            icon: Iconsax.add,
            onPressed: () => _openAllProducts(context),
          ),
        ],
      ),

      body: CatalogBuilder(
        builder: (context, catalog) {
          return BlocBuilder<WishlistCubit, WishlistState>(
            builder: (context, state) {
              final products = catalog.products
                  .where((p) => state.isFavorite(p.id))
                  .toList();
              if (products.isEmpty) {
                return EmptyState(
                  icon: Iconsax.heart,
                  title: "Your wishlist is empty",
                  subTitle: "Tap the heart on any product to save it here.",
                  buttonText: "Browse Products",
                  onPressed: () => _openAllProducts(context),
                );
              }
              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(YSizes.defaultSpace),
                  child: GridLayout(
                    itemCount: products.length,
                    itemBuilder: (_, index) =>
                        VerticalProductCard(product: products[index]),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
