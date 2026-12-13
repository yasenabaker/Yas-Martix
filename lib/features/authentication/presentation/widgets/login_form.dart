import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/constants/text_strings.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/core/utils/validators/validation.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/features/authentication/presentation/widgets/auth_submit_button.dart';
import 'package:yas_martix/features/authentication/presentation/widgets/password_field.dart';
import 'package:yas_martix/features/authentication/presentation/widgets/remember_me_and_forgot_password.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();

  /// Validate only after the first submit, then on every change,
  /// so errors disappear as soon as the user fixes them.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _rememberMe = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _signIn() {
    setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().login(
      email: _email.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          !previous.isLoggedIn && current.isLoggedIn,
      listener: (context, state) => YHelperFunctions.navigateAndRemoveUntil(
        context,
        AppRoutes.navigationMenu,
      ),
      builder: (context, state) {
        return Form(
          key: _formKey,
          autovalidateMode: _autovalidateMode,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: YSizes.spaceBtwSections,
            ),
            child: Column(
              children: [
                /// Email
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  validator: YValidator.validateEmail,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Iconsax.direct_right),
                    labelText: YTexts.email,
                  ),
                ),
                const SizedBox(height: YSizes.spaceBtwInputFields),

                /// Password
                PasswordField(
                  controller: _password,
                  validator: (value) =>
                      YValidator.validateEmptyText(YTexts.password, value),
                  onFieldSubmitted: (_) => _signIn(),
                ),
                const SizedBox(height: YSizes.spaceBtwInputFields / 2),

                /// Remember Me & Forgot Password
                RememberMeAndForgotPassword(
                  rememberMe: _rememberMe,
                  onRememberMeChanged: (value) =>
                      setState(() => _rememberMe = value),
                ),
                const SizedBox(height: YSizes.spaceBtwSections),

                /// Sign In Button
                AuthSubmitButton(
                  text: YTexts.signIn,
                  isLoading: state.isLoading,
                  onPressed: _signIn,
                ),
                const SizedBox(height: YSizes.spaceBtwItems),

                /// Create Account Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => YHelperFunctions.navigateToScreen(
                      context,
                      AppRoutes.signUpScreen,
                    ),
                    child: const Text(YTexts.createAccount),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
