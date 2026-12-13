import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/layouts/status_page_layout.dart';
import 'package:yas_martix/core/common/widgets/layouts/page_body.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/success_screen/success_screen.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/text_strings.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () => YHelperFunctions.navigateAndRemoveUntil(
              context,
              AppRoutes.loginScreen,
            ),
            icon: Icon(CupertinoIcons.clear),
          ),
        ],
      ),

      body: PageBody(
        child: StatusPageLayout(
          image: YImageStrings.verifyEmail,
          title: YTexts.confirmEmailTitle,
          email: context.watch<AuthCubit>().state.user?.email ?? "",
          subTitle: YTexts.confirmEmailSubTitle,
          actions: [
            AppButton(
              text: YTexts.continueText,
              onPressed: () => YHelperFunctions.navigateToScreen(
                context,
                AppRoutes.successScreen,
                arguments: SuccessScreenArgs.accountCreated(),
              ),
            ),
            AppButton.text(
              text: YTexts.resendEmail,
              onPressed: () => YHelperFunctions.showSnackBar(
                context,
                "Verification email sent again",
              ),
            ),
          ],
        ),
      ),
    );
  }
}
