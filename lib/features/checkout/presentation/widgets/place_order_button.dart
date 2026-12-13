import 'package:flutter/material.dart';
import 'package:yas_martix/core/extensions/price_extension.dart';
import 'package:yas_martix/core/common/widgets/buttons/bottom_action_bar.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/success_screen/success_screen.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';
import 'package:yas_martix/features/order/cubits/order_cubit/order_cubit.dart';
import 'package:yas_martix/features/personalization/cubits/address_cubit/address_cubit.dart';

/// Saves the order, clears the cart and shows the success screen.
class PlaceOrderButton extends StatelessWidget {
  final CheckoutSummary summary;

  const PlaceOrderButton({super.key, required this.summary});

  void _placeOrder(BuildContext context) {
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

    // Keep the bottom navigation underneath so "Continue Shopping" goes back to it.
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
    return BottomActionBar(
      child: AppButton(
        text: "Place Order ${summary.total.asPrice}",
        onPressed: () => _placeOrder(context),
      ),
    );
  }
}
