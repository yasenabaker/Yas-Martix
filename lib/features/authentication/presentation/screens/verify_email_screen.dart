import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/common/widgets/layouts/page_body.dart';
import 'package:yas_martix/core/common/widgets/layouts/status_page_layout.dart';
import 'package:yas_martix/core/common/widgets/success_screen/success_screen.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/text_strings.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/features/authentication/presentation/widgets/auth_feedback_listener.dart';

/// Waits for the user to click the link in the verification email.
///
/// Like the course, it checks automatically, but every 5 seconds instead
/// of every second (fewer requests, same feel), and stops when the
/// screen closes. "Continue" checks right away.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  static const Duration checkInterval = Duration(seconds: 5);

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      VerifyEmailScreen.checkInterval,
      (_) => context.read<AuthCubit>().checkEmailVerified(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _backToLogin() async {
    await context.read<AuthCubit>().logout();
    if (mounted) {
      YHelperFunctions.navigateAndRemoveUntil(context, AppRoutes.loginScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AuthCubit>();
    return AuthFeedbackListener(
      onStatus: (context, state) {
        if (state.status != AuthStatus.verified) return;
        _timer?.cancel();
        YHelperFunctions.navigateAndRemoveUntil(
          context,
          AppRoutes.successScreen,
          arguments: SuccessScreenArgs.accountCreated(),
        );
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              onPressed: _backToLogin,
              icon: const Icon(CupertinoIcons.clear),
            ),
          ],
        ),
        body: PageBody(
          child: StatusPageLayout(
            image: YImageStrings.verifyEmail,
            title: YTexts.confirmEmailTitle,
            email: context.select((AuthCubit c) => c.state.user?.email) ?? "",
            subTitle: YTexts.confirmEmailSubTitle,
            actions: [
              AppButton(
                text: YTexts.continueText,
                onPressed: () => cubit.checkEmailVerified(showErrors: true),
              ),
              BlocBuilder<AuthCubit, AuthState>(
                buildWhen: (previous, current) =>
                    previous.isLoading != current.isLoading,
                builder: (context, state) => AppButton.text(
                  text: YTexts.resendEmail,
                  isLoading: state.isLoading,
                  onPressed: cubit.resendVerificationEmail,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
