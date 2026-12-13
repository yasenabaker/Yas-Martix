import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/layouts/status_page_layout.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/core/common/styles/spacing_styles.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/text_strings.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

/// Route arguments for [SuccessScreen]. The screen is reused after
/// sign-up and after a successful payment.
class SuccessScreenArgs {
  /// A Lottie `.json` animation or a normal image.
  final String image;
  final String title, subTitle, buttonText;
  final void Function(BuildContext context) onPressed;

  const SuccessScreenArgs({
    required this.image,
    required this.title,
    required this.subTitle,
    required this.buttonText,
    required this.onPressed,
  });

  /// Default: account created -> go to the home screen.
  static SuccessScreenArgs accountCreated() => SuccessScreenArgs(
    image: YImageStrings.emailVerified,
    title: YTexts.yourAccountCreatedTitle,
    subTitle: YTexts.yourAccountCreatedSubTitle,
    buttonText: YTexts.continueText,
    onPressed: (context) {
      final authCubit = context.read<AuthCubit>();
      // Leave the auth screens first, then sign in, so the login
      // screen's listener is already gone and does not navigate twice.
      YHelperFunctions.navigateAndRemoveUntil(
        context,
        AppRoutes.navigationMenu,
      );
      authCubit.completeSignUp();
    },
  );
}

class SuccessScreen extends StatelessWidget {
  final SuccessScreenArgs args;

  const SuccessScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: YSpacingStyles.paddingWithAppBarHeight * 1.4,
          child: StatusPageLayout(
            image: args.image,
            title: args.title,
            subTitle: args.subTitle,
            actions: [
              AppButton(
                text: args.buttonText,
                onPressed: () => args.onPressed(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
