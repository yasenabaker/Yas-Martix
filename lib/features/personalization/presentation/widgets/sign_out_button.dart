import 'package:flutter/material.dart';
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

  void _signOut(BuildContext context) {
    context.read<AuthCubit>().logout();
    YHelperFunctions.navigateAndRemoveUntil(context, AppRoutes.loginScreen);
  }

  @override
  Widget build(BuildContext context) {
    if (outlined) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: () => _signOut(context),
          child: const Text("Logout"),
        ),
      );
    }
    return TextButton(
      onPressed: () => _signOut(context),
      child: const Text("Sign Out", style: TextStyle(color: YAppColors.red)),
    );
  }
}
