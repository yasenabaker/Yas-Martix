import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/layouts/status_page_layout.dart';
import 'package:yas_martix/core/common/widgets/layouts/page_body.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

import '../../../../core/constants/text_strings.dart';
import '../../../../core/navigation/app_routes.dart';

class ResetPasswordScreen extends StatelessWidget {
  final String email;

  const ResetPasswordScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () => Navigator.of(
              context,
              rootNavigator: true,
            ).pushNamedAndRemoveUntil(AppRoutes.loginScreen, (route) => false),
            icon: Icon(CupertinoIcons.clear),
          ),
        ],
      ),

      body: PageBody(
        child: StatusPageLayout(
          image: YImageStrings.verifyEmail,
          title: YTexts.changeYourPasswordTitle,
          email: email,
          subTitle: YTexts.changeYourPasswordSubTitle,
          actions: [
            AppButton(
              text: YTexts.done,
              onPressed: () => YHelperFunctions.navigateAndRemoveUntil(
                context,
                AppRoutes.loginScreen,
              ),
            ),
            AppButton.text(
              text: YTexts.resendPassword,
              onPressed: () => YHelperFunctions.showSnackBar(
                context,
                "We sent the reset link again to $email",
              ),
            ),
          ],
        ),
      ),
    );
  }
}
