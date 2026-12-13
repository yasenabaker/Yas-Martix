import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

import '../../../../constants/app_colors.dart';

class CartCounterIcon extends StatelessWidget {
  final Color? iconColor;

  const CartCounterIcon({super.key, this.iconColor});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return Stack(
      children: [
        IconButton(
          onPressed: () =>
              YHelperFunctions.navigateToScreen(context, AppRoutes.cart),
          icon: Icon(
            Iconsax.shopping_bag,
            color:
                iconColor ?? (isDarkMode ? YAppColors.white : YAppColors.black),
          ),
        ),
        BlocBuilder<CartCubit, CartState>(
          builder: (context, state) {
            if (state.isEmpty) return const SizedBox.shrink();
            return Positioned(
              right: 0,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: iconColor != null
                      ? YAppColors.black
                      : isDarkMode
                      ? YAppColors.white
                      : YAppColors.black,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Center(
                  child: Text(
                    state.itemsCount.toString(),
                    style: Theme.of(context).textTheme.labelLarge!.copyWith(
                      color: iconColor != null
                          ? YAppColors.white
                          : isDarkMode
                          ? YAppColors.black
                          : YAppColors.white,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
