import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/features/authentication/presentation/widgets/auth_feedback_listener.dart';
import 'package:yas_martix/features/authentication/presentation/widgets/email_field.dart';
import 'package:yas_martix/core/common/widgets/layouts/page_body.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/constants/text_strings.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/navigation/app_routes.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  /// Validate only after the first submit, then on every change,
  /// so errors disappear as soon as the user fixes them.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().sendPasswordResetEmail(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    return AuthFeedbackListener(
      onStatus: (context, state) {
        if (state.status == AuthStatus.resetEmailSent) {
          YHelperFunctions.navigateToScreen(
            context,
            AppRoutes.resetPassword,
            arguments: _email.text.trim(),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(CupertinoIcons.clear),
            ),
          ],
        ),
        body: PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Title & Sub-Title
              Text(
                YTexts.forgetPasswordTitle,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: YSizes.spaceBtwItems),
              Text(
                YTexts.forgetPasswordSubTitle,
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                  color: YAppColors.darkGrey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: YSizes.spaceBtwSections * 2),

              /// Text Field
              Form(
                key: _formKey,
                autovalidateMode: _autovalidateMode,
                child: EmailField(controller: _email),
              ),
              const SizedBox(height: YSizes.spaceBtwSections),

              /// Submit Button
              BlocBuilder<AuthCubit, AuthState>(
                buildWhen: (previous, current) =>
                    previous.isLoading != current.isLoading,
                builder: (context, state) => AppButton(
                  text: YTexts.submit,
                  isLoading: state.isLoading,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
