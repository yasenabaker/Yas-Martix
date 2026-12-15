import 'package:flutter/material.dart';
import 'package:yas_martix/features/authentication/presentation/widgets/email_field.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/constants/text_strings.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/core/utils/validators/validation.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/features/authentication/presentation/widgets/auth_feedback_listener.dart';
import 'package:yas_martix/features/authentication/presentation/widgets/password_field.dart';
import 'package:yas_martix/features/authentication/presentation/widgets/terms_and_conditions_checkbox.dart';

class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _formKey = GlobalKey<FormState>();

  /// Validate only after the first submit, then on every change,
  /// so errors disappear as soon as the user fixes them.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _userName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _acceptedTerms = false;

  @override
  void dispose() {
    for (final controller in [
      _firstName,
      _lastName,
      _userName,
      _email,
      _phone,
      _password,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _signUp() async {
    setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptedTerms) {
      YHelperFunctions.showSnackBar(
        context,
        "Please accept the Privacy Policy and Terms of Use",
      );
      return;
    }
    FocusScope.of(context).unfocus();
    await context.read<AuthCubit>().signUp(
      firstName: _firstName.text,
      lastName: _lastName.text,
      userName: _userName.text,
      email: _email.text,
      phoneNumber: _phone.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthFeedbackListener(
      onStatus: (context, state) {
        if (state.status == AuthStatus.signedUp) {
          YHelperFunctions.navigateToScreen(
            context,
            AppRoutes.verifyEmailScreen,
          );
        }
      },
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// FirstName & LastName
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _firstName,
                    validator: (v) =>
                        YValidator.validateEmptyText(YTexts.firstName, v),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Iconsax.user),
                      labelText: YTexts.firstName,
                    ),
                  ),
                ),
                const SizedBox(width: YSizes.spaceBtwInputFields),
                Expanded(
                  child: TextFormField(
                    controller: _lastName,
                    validator: (v) =>
                        YValidator.validateEmptyText(YTexts.lastName, v),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Iconsax.user),
                      labelText: YTexts.lastName,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: YSizes.spaceBtwInputFields),

            /// UserName
            TextFormField(
              controller: _userName,
              validator: (v) =>
                  YValidator.validateEmptyText(YTexts.userName, v),
              decoration: const InputDecoration(
                prefixIcon: Icon(Iconsax.user_edit),
                labelText: YTexts.userName,
              ),
            ),
            const SizedBox(height: YSizes.spaceBtwInputFields),

            /// E-Mail
            EmailField(controller: _email),
            const SizedBox(height: YSizes.spaceBtwInputFields),

            /// PhoneNumber
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              validator: YValidator.validatePhoneNumber,
              decoration: const InputDecoration(
                prefixIcon: Icon(Iconsax.call),
                labelText: YTexts.phoneNumber,
              ),
            ),
            const SizedBox(height: YSizes.spaceBtwInputFields),

            /// Password
            PasswordField(
              controller: _password,
              validator: YValidator.validatePassword,
            ),
            const SizedBox(height: YSizes.spaceBtwSections),

            /// Terms & conditions checkBox
            TermsAndConditionsCheckbox(
              value: _acceptedTerms,
              onChanged: (value) => setState(() => _acceptedTerms = value),
            ),
            const SizedBox(height: YSizes.spaceBtwSections),

            /// Sign Up Button
            BlocBuilder<AuthCubit, AuthState>(
              buildWhen: (previous, current) =>
                  previous.isLoading != current.isLoading,
              builder: (context, state) => AppButton(
                text: YTexts.signUp,
                isLoading: state.isLoading,
                onPressed: _signUp,
              ),
            ),
            const SizedBox(height: YSizes.spaceBtwSections),
          ],
        ),
      ),
    );
  }
}
