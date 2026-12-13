import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/empty_state/empty_state.dart';
import 'package:yas_martix/core/common/widgets/products/cart/coupon_code.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:yas_martix/features/cart/presentation/widgets/cart_items.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';
import 'package:yas_martix/features/checkout/presentation/widgets/billing_details_card.dart';
import 'package:yas_martix/features/checkout/presentation/widgets/place_order_button.dart';
import 'package:yas_martix/features/personalization/cubits/address_cubit/address_cubit.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cartState = context.watch<CartCubit>().state;
    final checkoutState = context.watch<CheckoutCubit>().state;
    final address = context.watch<AddressCubit>().state.selectedAddress;
    final summary = checkoutState.summary(
      cartState.subtotal,
      address?.country ?? "",
    );

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(
          "Order Review",
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),

      body: cartState.isEmpty
          ? const EmptyState(
              icon: Iconsax.shopping_bag,
              title: "Nothing to check out",
              subTitle: "Your cart is empty.",
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(YSizes.defaultSpace),
                child: Column(
                  children: [
                    /// -- Product List
                    const CartItems(showAddRemoveButton: false),
                    const SizedBox(height: YSizes.spaceBtwSections),

                    /// -- Coupon TextField
                    const CouponCode(),
                    const SizedBox(height: YSizes.spaceBtwSections),

                    /// -- Billing, Payment & Address
                    BillingDetailsCard(summary: summary),
                  ],
                ),
              ),
            ),

      /// Place Order Button
      bottomNavigationBar: cartState.isEmpty
          ? null
          : PlaceOrderButton(summary: summary),
    );
  }
}
