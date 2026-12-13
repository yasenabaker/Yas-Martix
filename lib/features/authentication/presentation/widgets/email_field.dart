import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/constants/text_strings.dart';
import 'package:yas_martix/core/utils/validators/validation.dart';

/// Email field with the app's icon, keyboard and validation.
/// Used by login, sign up and forgot password.
class EmailField extends StatelessWidget {
  final TextEditingController controller;

  const EmailField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      validator: YValidator.validateEmail,
      decoration: const InputDecoration(
        prefixIcon: Icon(Iconsax.direct_right),
        labelText: YTexts.email,
      ),
    );
  }
}
