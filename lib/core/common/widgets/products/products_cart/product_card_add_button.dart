import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/cart_item_model.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';

/// The dark "+" corner on product cards.
/// Adds the product with its first colour and size, and shows how many
/// pieces of that variation are already in the cart.
class ProductCardAddButton extends StatelessWidget {
  final ProductModel product;

  const ProductCardAddButton({super.key, required this.product});

  CartItemModel get _defaultItem => CartItemModel(
    product: product,
    color: product.colors.isEmpty ? null : product.colors.first,
    size: product.sizes.isEmpty ? null : product.sizes.first,
  );

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        final quantity = state.quantityOf(_defaultItem.key);
        return GestureDetector(
          onTap: () {
            if (_defaultItem.stock <= 0) {
              YHelperFunctions.showSnackBar(
                context,
                product.inStock
                    ? "Choose a colour and size on the product page"
                    : "${product.title} is out of stock",
              );
              return;
            }
            context.read<CartCubit>().addToCart(
              product,
              color: _defaultItem.color,
              size: _defaultItem.size,
            );
            YHelperFunctions.showSnackBar(
              context,
              "${product.title} added to cart",
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: quantity > 0 ? YAppColors.primary : YAppColors.dark,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(YSizes.cardRadiusLg),
                bottomRight: Radius.circular(YSizes.productImageRadius),
              ),
            ),
            child: SizedBox(
              width: YSizes.iconLg * 1.2,
              height: YSizes.iconLg * 1.2,
              child: Center(
                child: quantity > 0
                    ? Text(
                        quantity.toString(),
                        style: Theme.of(
                          context,
                        ).textTheme.bodyLarge!.apply(color: YAppColors.white),
                      )
                    : const Icon(Iconsax.add, color: YAppColors.white),
              ),
            ),
          ),
        );
      },
    );
  }
}
