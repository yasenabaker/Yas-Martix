import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/icons/circular_icon.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/features/wishlist/cubits/wishlist_cubit/wishlist_cubit.dart';

/// Heart button that adds / removes a product from the wishlist.
class FavoriteIcon extends StatelessWidget {
  final String productId;

  const FavoriteIcon({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return BlocBuilder<WishlistCubit, WishlistState>(
      buildWhen: (previous, current) =>
          previous.isFavorite(productId) != current.isFavorite(productId),
      builder: (context, state) {
        final isFavorite = state.isFavorite(productId);
        return CircularIcon(
          icon: isFavorite ? Iconsax.heart5 : Iconsax.heart,
          iconColor: isFavorite
              ? YAppColors.red
              : (isDarkMode ? YAppColors.white : YAppColors.black),
          onPressed: () =>
              context.read<WishlistCubit>().toggleFavorite(productId),
        );
      },
    );
  }
}
