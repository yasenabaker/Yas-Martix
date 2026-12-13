import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/images/circular_image.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';

class UserProfileTile extends StatelessWidget {
  const UserProfileTile({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final user = state.user;
        return ListTile(
          leading: CircularImage(
            imageURL: user?.image ?? YImageStrings.user,
            width: 50,
            height: 50,
          ),
          title: Text(
            user?.fullName ?? "Guest",
            style: Theme.of(
              context,
            ).textTheme.headlineSmall!.apply(color: YAppColors.white),
          ),
          subtitle: Text(
            user?.email ?? "",
            style: Theme.of(
              context,
            ).textTheme.bodyMedium!.apply(color: YAppColors.white),
          ),
          trailing: IconButton(
            onPressed: () => YHelperFunctions.navigateToScreen(
              context,
              AppRoutes.userProfile,
            ),
            icon: const Icon(Iconsax.edit, color: YAppColors.white),
          ),
        );
      },
    );
  }
}
