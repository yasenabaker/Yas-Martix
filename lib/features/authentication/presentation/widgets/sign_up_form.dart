import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/constants/text_strings.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/core/utils/validators/validation.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';

class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _userName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  bool _acceptedTerms = false;

  @override
  void dispose() {
    for (final c in [
      _firstName,
      _lastName,
      _userName,
      _email,
      _phone,
      _password,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _signUp() async {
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
    );
    if (mounted) {
      YHelperFunctions.navigateToScreen(context, AppRoutes.verifyEmailScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = YHelperFunctions.isDarkMode(context);
    final linkStyle = Theme.of(context).textTheme.bodyMedium!.copyWith(
      fontSize: 13,
      color: isDark ? YAppColors.light : YAppColors.primary,
      decoration: TextDecoration.underline,
      decorationColor: isDark ? YAppColors.light : YAppColors.primary,
    );
    final smallStyle = Theme.of(
      context,
    ).textTheme.bodySmall!.copyWith(fontSize: 12);

    return Form(
      key: _formKey,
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
            validator: (v) => YValidator.validateEmptyText(YTexts.userName, v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Iconsax.user_edit),
              labelText: YTexts.userName,
            ),
          ),
          const SizedBox(height: YSizes.spaceBtwInputFields),

          /// E-Mail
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
          TextFormField(
            controller: _password,
            obscureText: _hidePassword,
            validator: YValidator.validatePassword,
            decoration: InputDecoration(
              prefixIcon: const Icon(Iconsax.password_check),
              labelText: YTexts.password,
              suffixIcon: IconButton(
                onPressed: () => setState(() => _hidePassword = !_hidePassword),
                icon: Icon(_hidePassword ? Iconsax.eye_slash : Iconsax.eye),
              ),
            ),
          ),
          const SizedBox(height: YSizes.spaceBtwSections),

          /// Terms & conditions checkBox
          Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: _acceptedTerms,
                  onChanged: (value) =>
                      setState(() => _acceptedTerms = value ?? false),
                ),
              ),
              const SizedBox(width: YSizes.spaceBtwItems),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${YTexts.iAgreeTo} ', style: smallStyle),
                      TextSpan(text: YTexts.privacyPolicy, style: linkStyle),
                      TextSpan(text: ' ${YTexts.and} ', style: smallStyle),
                      TextSpan(text: YTexts.termsOfUse, style: linkStyle),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: YSizes.spaceBtwSections),

          /// Sign Up Button
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) => SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: state.isLoading ? null : _signUp,
                child: state.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(YTexts.signUp),
              ),
            ),
          ),
          const SizedBox(height: YSizes.spaceBtwSections),
        ],
      ),
    );
  }
}
