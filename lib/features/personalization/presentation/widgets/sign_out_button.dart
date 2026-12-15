import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';

/// Signs out and returns to the login screen.
/// [outlined] is the full-width button on Settings; the text style is used on Profile.
class SignOutButton extends StatelessWidget {
  final bool outlined;

  const SignOutButton({super.key, this.outlined = false});

  Future<void> _signOut(BuildContext context) async {
    await context.read<AuthCubit>().logout();
    if (context.mounted) {
      YHelperFunctions.navigateAndRemoveUntil(context, AppRoutes.loginScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (outlined) {
      return AppButton.outlined(
        text: "Logout",
        onPressed: () => _signOut(context),
      );
    }
    return AppButton.text(
      text: "Sign Out",
      foregroundColor: YAppColors.red,
      fullWidth: false,
      onPressed: () => _signOut(context),
    );
  }
}
