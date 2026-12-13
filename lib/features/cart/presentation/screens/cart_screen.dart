import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/empty_state/empty_state.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:yas_martix/features/cart/presentation/widgets/cart_items.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        return Scaffold(
          appBar: CustomAppBar(
            showBackArrow: true,
            title: Text(
              "Cart",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),

          body: state.isEmpty
              ? EmptyState(
                  icon: Iconsax.shopping_bag,
                  title: "Your cart is empty",
                  subTitle: "Add products you like and they will show here.",
                  buttonText: "Start Shopping",
                  onPressed: () => Navigator.of(context).pop(),
                )
              : const Padding(
                  padding: EdgeInsets.all(YSizes.defaultSpace),

                  /// -- Items in Cart --
                  child: CartItems(),
                ),

          /// Checkout Button
          bottomNavigationBar: state.isEmpty
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(YSizes.defaultSpace),
                    child: ElevatedButton(
                      onPressed: () => YHelperFunctions.navigateToScreen(
                        context,
                        AppRoutes.checkout,
                      ),
                      child: Text(
                        "Checkout \$${state.subtotal.toStringAsFixed(2)}",
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
