import 'package:flutter/material.dart';

/// Small dialog to edit one text value (name, phone, ...).
class EditValueDialog extends StatefulWidget {
  final String title;
  final String initialValue;
  final String? Function(String?) validator;
  final void Function(String value) onSave;

  const EditValueDialog({
    super.key,
    required this.title,
    required this.initialValue,
    required this.validator,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String initialValue,
    required String? Function(String?) validator,
    required void Function(String value) onSave,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => EditValueDialog(
        title: title,
        initialValue: initialValue,
        validator: validator,
        onSave: onSave,
      ),
    );
  }

  @override
  State<EditValueDialog> createState() => _EditValueDialogState();
}

class _EditValueDialogState extends State<EditValueDialog> {
  final _formKey = GlobalKey<FormState>();

  /// Validate only after the first submit, then on every change,
  /// so errors disappear as soon as the user fixes them.
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
    if (!_formKey.currentState!.validate()) return;
    widget.onSave(_controller.text.trim());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Edit ${widget.title}"),
      content: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          validator: widget.validator,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Cancel"),
        ),
        TextButton(onPressed: _save, child: const Text("Save")),
      ],
    );
  }
}
