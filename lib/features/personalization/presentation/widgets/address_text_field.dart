import 'package:flutter/material.dart';
import 'package:yas_martix/core/utils/validators/validation.dart';

/// Text field used by the address form. Required by default.
class AddressTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;

  const AddressTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.validator,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator:
          validator ?? (value) => YValidator.validateEmptyText(label, value),
      decoration: InputDecoration(prefixIcon: Icon(icon), labelText: label),
    );
  }
}
