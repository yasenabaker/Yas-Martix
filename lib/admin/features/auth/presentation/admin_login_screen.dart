import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/core/widgets/admin_loader.dart';
import 'package:yas_martix/admin/features/auth/cubit/admin_auth_cubit.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/constants/text_strings.dart';
import 'package:yas_martix/core/utils/validators/validation.dart';
import 'package:yas_martix/features/authentication/presentation/widgets/email_field.dart';
import 'package:yas_martix/features/authentication/presentation/widgets/password_field.dart';

/// Admin sign-in (course video 66): a centred card, the same on every
/// screen size. There is no sign-up: admins are made in the console.
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _rememberMe = false;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    context.read<AdminAuthCubit>().rememberedEmail().then((email) {
      if (!mounted || email == null || _email.text.isNotEmpty) return;
      setState(() {
        _email.text = email;
        _rememberMe = true;
      });
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
    if (!_formKey.currentState!.validate()) return;
    context.read<AdminAuthCubit>().login(
      email: _email.text,
      password: _password.text,
      rememberMe: _rememberMe,
    );
  }

  void _forgotPassword() {
    final error = YValidator.validateEmail(_email.text);
    if (error != null) {
      YLoaders.warning(context, "Enter your email first", message: error);
      return;
    }
    context.read<AdminAuthCubit>().sendPasswordReset(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: dark ? YAppColors.dark : YAppColors.light,
      body: BlocConsumer<AdminAuthCubit, AdminAuthState>(
        listener: (context, state) {
          if (state.errorMessage.isNotEmpty) {
            YLoaders.error(
              context,
              "Sign in failed",
              message: state.errorMessage,
            );
          } else if (state.infoMessage.isNotEmpty) {
            YLoaders.success(context, "Email sent", message: state.infoMessage);
          }
        },
        builder: (context, state) {
          if (state.status == AdminAuthStatus.loading) {
            return const AdminLoader(text: "Logging you in...");
          }
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(YSizes.md),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: AdminCard(
                  padding: const EdgeInsets.all(YSizes.lg),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: _autovalidateMode,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image.asset(
                          dark
                              ? YImageStrings.darkAppLogo
                              : YImageStrings.lightAppLogo,
                          height: 64,
                        ),
                        const SizedBox(height: YSizes.spaceBtwSections),
                        Text(
                          YTexts.loginTitle,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: YSizes.sm),
                        Text(
                          YTexts.loginSubTitle,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: YSizes.spaceBtwSections),
                        EmailField(controller: _email),
                        const SizedBox(height: YSizes.spaceBtwInputFields),
                        PasswordField(
                          controller: _password,
                          validator: (value) =>
                              YValidator.validateEmptyText("Password", value),
                          onFieldSubmitted: (_) => _submit(),
                        ),
                        const SizedBox(height: YSizes.sm),
                        // Remember Me on the left, the link on the right.
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: _rememberMe,
                                    onChanged: (value) => setState(
                                      () => _rememberMe = value ?? false,
                                    ),
                                  ),
                                  const Flexible(
                                    child: Text(
                                      YTexts.rememberMe,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: _forgotPassword,
                              child: const Text(YTexts.forgetPassword),
                            ),
                          ],
                        ),
                        const SizedBox(height: YSizes.spaceBtwItems),
                        AppButton(text: YTexts.signIn, onPressed: _submit),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
