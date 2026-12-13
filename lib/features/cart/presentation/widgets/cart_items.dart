import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:yas_martix/features/cart/presentation/widgets/cart_item.dart';

class CartItems extends StatelessWidget {
  final bool showAddRemoveButton;

  const CartItems({super.key, this.showAddRemoveButton = true});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        return ListView.separated(
          shrinkWrap: true,
          physics: showAddRemoveButton
              ? null
              : const NeverScrollableScrollPhysics(),
          separatorBuilder: (_, _) =>
              const SizedBox(height: YSizes.spaceBtwSections),
          itemCount: state.items.length,
          itemBuilder: (_, index) {
            final item = state.items[index];
            return CartItem(
              key: ValueKey(item.key),
              item: item,
              showAddRemoveButton: showAddRemoveButton,
            );
          },
        );
      },
    );
  }
}
