import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

class CartCheckoutButton extends StatelessWidget {
  final double subtotal;

  const CartCheckoutButton({super.key, required this.subtotal});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(YSizes.defaultSpace),
        child: ElevatedButton(
          onPressed: () =>
              YHelperFunctions.navigateToScreen(context, AppRoutes.checkout),
          child: Text("Checkout \$${subtotal.toStringAsFixed(2)}"),
        ),
      ),
    );
  }
}
