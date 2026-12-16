import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/icons/circular_icon.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:yas_martix/features/product_details/cubits/product_details_cubit/product_details_cubit.dart';

class BottomAddToCart extends StatelessWidget {
  const BottomAddToCart({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);
    final cubit = context.read<ProductDetailsCubit>();
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: YSizes.defaultSpace,
          vertical: YSizes.defaultSpace / 2,
        ),
        decoration: BoxDecoration(
          color: isDarkMode ? YAppColors.darkerGrey : YAppColors.light,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(YSizes.cardRadiusLg),
            topRight: Radius.circular(YSizes.cardRadiusLg),
          ),
        ),
        child: BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
          builder: (context, state) {
            final inStock = cubit.stock > 0;
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircularIcon(
                      icon: Iconsax.minus,
                      backgroundColor: YAppColors.darkGrey,
                      width: 40,
                      height: 40,
                      iconColor: YAppColors.white,
                      onPressed: state.quantity > 1
                          ? cubit.decreaseQuantity
                          : null,
                    ),
                    const SizedBox(width: YSizes.spaceBtwItems),
                    Text(
                      state.quantity.toString(),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(width: YSizes.spaceBtwItems),
                    CircularIcon(
                      icon: Iconsax.add,
                      backgroundColor: YAppColors.black,
                      width: 40,
                      height: 40,
                      iconColor: YAppColors.white,
                      onPressed: state.quantity < cubit.stock
                          ? cubit.increaseQuantity
                          : null,
                    ),
                  ],
                ),
                const SizedBox(width: YSizes.spaceBtwItems),
                Flexible(
                  child: ElevatedButton(
                    onPressed: inStock
                        ? () {
                            cubit.addSelectionToCart(context.read<CartCubit>());
                            YHelperFunctions.showSnackBar(
                              context,
                              "${cubit.product.title} added to cart",
                            );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(YSizes.md),
                      backgroundColor: YAppColors.black,
                      side: const BorderSide(color: YAppColors.black),
                    ),
                    // On a narrow screen with large text the label shrinks
                    // to fit instead of being cut (ISSUES_LOG UI-01).
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(inStock ? "Add To Cart" : "Out of Stock"),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
