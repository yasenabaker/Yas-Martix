import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:yas_martix/features/product_details/cubits/product_details_cubit/product_details_cubit.dart';

/// Adds the selected colour, size and quantity, then opens the cart.
class BuyNowButton extends StatelessWidget {
  const BuyNowButton({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductDetailsCubit>();

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: cubit.product.inStock
            ? () {
                cubit.addSelectionToCart(context.read<CartCubit>());
                YHelperFunctions.navigateToScreen(context, AppRoutes.cart);
              }
            : null,
        child: const Text("Buy Now"),
      ),
    );
  }
}
