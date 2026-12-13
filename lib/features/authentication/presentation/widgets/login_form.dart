import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/constants/text_strings.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/core/utils/validators/validation.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  bool _rememberMe = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _signIn() {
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
                TextFormField(
                  controller: _password,
                  obscureText: _hidePassword,
                  validator: (value) =>
                      YValidator.validateEmptyText(YTexts.password, value),
                  onFieldSubmitted: (_) => _signIn(),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Iconsax.password_check),
                    labelText: YTexts.password,
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _hidePassword = !_hidePassword),
                      icon: Icon(
                        _hidePassword ? Iconsax.eye_slash : Iconsax.eye,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: YSizes.spaceBtwInputFields / 2),

                /// Remember Me & Forget Password
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    /// Remember Me
                    Row(
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: _rememberMe,
                            onChanged: (value) =>
                                setState(() => _rememberMe = value ?? false),
                          ),
                        ),
                        const SizedBox(width: YSizes.spaceBtwItems),
                        const Text(YTexts.rememberMe),
                      ],
                    ),

                    /// Forget Password
                    TextButton(
                      onPressed: () => YHelperFunctions.navigateToScreen(
                        context,
                        AppRoutes.forgetPassword,
                      ),
                      child: const Text(YTexts.forgetPassword),
                    ),
                  ],
                ),
                const SizedBox(height: YSizes.spaceBtwSections),

                /// Sign In Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: state.isLoading ? null : _signIn,
                    child: state.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(YTexts.signIn),
                  ),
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
