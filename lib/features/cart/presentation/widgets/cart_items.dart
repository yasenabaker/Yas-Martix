import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/features/cart/presentation/widgets/cart_item.dart';

class CartItems extends StatelessWidget {
  final bool showAddRemoveButton;
  const CartItems({super.key, this.showAddRemoveButton = true});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      separatorBuilder: (_, _) =>
          const SizedBox(height: YSizes.spaceBtwSections),
      itemCount: 2,
      itemBuilder: (_, index) {
        return CartItem(showAddRemoveButton: showAddRemoveButton);
      },
    );
  }
}
