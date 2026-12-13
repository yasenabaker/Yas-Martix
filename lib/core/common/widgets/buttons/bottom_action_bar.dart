import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// Holds the main button at the bottom of a screen
/// (Checkout, Place Order, Write a Review) with the same padding everywhere.
/// Use it as `bottomNavigationBar: BottomActionBar(child: AppButton(...))`.
class BottomActionBar extends StatelessWidget {
  final Widget child;

  const BottomActionBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(YSizes.defaultSpace),
        child: child,
      ),
    );
  }
}
