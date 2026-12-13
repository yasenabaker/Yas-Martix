import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/core/common/styles/spacing_styles.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';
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
    final width = YHelperFunctions.screenWidth(context) * 0.6;

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: YSpacingStyles.paddingWithAppBarHeight * 1.4,
          child: Column(
            children: [
              /// Image
              args.image.endsWith(".json")
                  ? Lottie.asset(args.image, width: width, fit: BoxFit.contain)
                  : Image(image: AssetImage(args.image), width: width),
              const SizedBox(height: YSizes.spaceBtwSections),

              /// Title & Sub-Title
              Text(
                args.title,
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: YSizes.spaceBtwItems),
              Text(
                args.subTitle,
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                  color: YAppColors.darkGrey,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: YSizes.spaceBtwSections),

              /// Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => args.onPressed(context),
                  child: Text(args.buttonText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
