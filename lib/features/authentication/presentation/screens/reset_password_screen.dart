import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/features/authentication/presentation/widgets/auth_feedback_listener.dart';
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
    return AuthFeedbackListener(
      onStatus: (context, state) {
        if (state.status == AuthStatus.resetEmailSent) {
          YLoaders.success(
            context,
            "Email sent",
            message: "We sent the reset link again to $email",
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              onPressed: () => Navigator.of(context, rootNavigator: true)
                  .pushNamedAndRemoveUntil(
                    AppRoutes.loginScreen,
                    (route) => false,
                  ),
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
              BlocBuilder<AuthCubit, AuthState>(
                buildWhen: (previous, current) =>
                    previous.isLoading != current.isLoading,
                builder: (context, state) => AppButton.text(
                  text: YTexts.resendPassword,
                  isLoading: state.isLoading,
                  onPressed: () =>
                      context.read<AuthCubit>().sendPasswordResetEmail(email),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
