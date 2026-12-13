import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/common/widgets/empty_state/empty_state.dart';
import 'package:yas_martix/core/common/widgets/products/cart/coupon_code.dart';
import 'package:yas_martix/core/common/widgets/success_screen/success_screen.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:yas_martix/features/cart/presentation/widgets/cart_items.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';
import 'package:yas_martix/features/checkout/presentation/widgets/billing_address_section.dart';
import 'package:yas_martix/features/checkout/presentation/widgets/billing_amount_section.dart';
import 'package:yas_martix/features/checkout/presentation/widgets/billing_payment_section.dart';
import 'package:yas_martix/features/order/cubits/order_cubit/order_cubit.dart';
import 'package:yas_martix/features/personalization/cubits/address_cubit/address_cubit.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  void _placeOrder(BuildContext context, CheckoutSummary summary) {
    final address = context.read<AddressCubit>().state.selectedAddress;
    if (address == null) {
      YHelperFunctions.showSnackBar(
        context,
        "Please add a shipping address first",
      );
      return;
    }
    final cart = context.read<CartCubit>();
    final checkout = context.read<CheckoutCubit>();

    final order = context.read<OrderCubit>().placeOrder(
      items: cart.state.items,
      address: address,
      paymentMethod: checkout.state.paymentMethod,
      summary: summary,
    );
    cart.clearCart();
    checkout.reset();

    Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
      AppRoutes.successScreen,
      (route) => route.settings.name == AppRoutes.navigationMenu,
      arguments: SuccessScreenArgs(
        image: YImageStrings.successfulPaymentIcon,
        title: "Payment Success!",
        subTitle:
            "Your order ${order.id} is confirmed and will arrive in about 3 days.",
        buttonText: "Continue Shopping",
        onPressed: (context) => Navigator.of(context).pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return BlocBuilder<CartCubit, CartState>(
      builder: (context, cartState) {
        return BlocBuilder<CheckoutCubit, CheckoutState>(
          builder: (context, checkoutState) {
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

                            /// -- Billing Section
                            RoundedContainer(
                              showBorder: true,
                              padding: const EdgeInsets.all(YSizes.md),
                              backgroundColor: isDarkMode
                                  ? YAppColors.black
                                  : YAppColors.white,
                              child: Column(
                                children: [
                                  /// Pricing
                                  BillingAmountSection(summary: summary),
                                  const SizedBox(height: YSizes.spaceBtwItems),

                                  /// Divider
                                  const Divider(),
                                  const SizedBox(height: YSizes.spaceBtwItems),

                                  /// Payment Methods
                                  const BillingPaymentSection(),
                                  const SizedBox(height: YSizes.spaceBtwItems),

                                  /// Address
                                  const BillingAddressSection(),
                                  const SizedBox(height: YSizes.spaceBtwItems),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

              /// Checkout Button
              bottomNavigationBar: cartState.isEmpty
                  ? null
                  : SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(YSizes.defaultSpace),
                        child: ElevatedButton(
                          onPressed: () => _placeOrder(context, summary),
                          child: Text(
                            "Place Order \$${summary.total.toStringAsFixed(2)}",
                          ),
                        ),
                      ),
                    ),
            );
          },
        );
      },
    );
  }
}
