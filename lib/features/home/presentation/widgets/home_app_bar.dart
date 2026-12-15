import 'package:yas_martix/core/data/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';

import '../../../../core/common/widgets/app_bar/custom_app_bar.dart';
import '../../../../core/common/widgets/products/products_cart/cart_menu_icon.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/text_strings.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomAppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            YTexts.homeAppBarTitle,
            style: Theme.of(
              context,
            ).textTheme.labelMedium!.copyWith(color: YAppColors.grey),
          ),
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) => Text(
              _displayName(state.user),
              style: Theme.of(
                context,
              ).textTheme.headlineSmall!.copyWith(color: YAppColors.white),
            ),
          ),
        ],
      ),
      actions: [CartCounterIcon(iconColor: YAppColors.white)],
    );
  }

  /// Full name, or the username for accounts without one yet.
  static String _displayName(UserModel? user) {
    if (user == null) return "";
    return user.fullName.isNotEmpty ? user.fullName : user.userName;
  }
}
