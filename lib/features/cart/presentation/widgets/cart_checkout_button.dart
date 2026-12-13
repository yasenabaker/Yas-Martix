import 'package:flutter/material.dart';
import 'package:yas_martix/core/extensions/price_extension.dart';
import 'package:yas_martix/core/common/widgets/buttons/bottom_action_bar.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

class CartCheckoutButton extends StatelessWidget {
  final double subtotal;

  const CartCheckoutButton({super.key, required this.subtotal});

  @override
  Widget build(BuildContext context) {
    return BottomActionBar(
      child: AppButton(
        text: "Checkout ${subtotal.asPrice}",
        onPressed: () =>
            YHelperFunctions.navigateToScreen(context, AppRoutes.checkout),
      ),
    );
  }
}
