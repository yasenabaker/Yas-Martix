import 'package:flutter/material.dart';

/// The look of an [AppButton]. Colours and shapes come from the app theme.
enum AppButtonType { primary, outlined, text }

/// The one button used across the app.
///
/// The shape and the full-width behaviour stay the same everywhere.
/// Only the text, the action and, when needed, the icon, type,
/// loading state or text colour change from one screen to another.
class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final IconData? icon;

  /// Shows a small spinner and disables the button.
  final bool isLoading;

  /// Takes the full width of its parent. True by default.
  final bool fullWidth;

  /// Overrides the theme text colour (e.g. red for sign out).
  final Color? foregroundColor;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.type = AppButtonType.primary,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    this.foregroundColor,
  });

  const AppButton.outlined({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    this.foregroundColor,
  }) : type = AppButtonType.outlined;

  const AppButton.text({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    this.foregroundColor,
  }) : type = AppButtonType.text;

  @override
  Widget build(BuildContext context) {
    final action = isLoading ? null : onPressed;
    final Widget? leading = icon == null ? null : Icon(icon);
    final Widget label = isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(text);

    final Widget button = switch (type) {
      AppButtonType.primary => ElevatedButton.icon(
        onPressed: action,
        icon: leading,
        label: label,
        style: ElevatedButton.styleFrom(foregroundColor: foregroundColor),
      ),
      AppButtonType.outlined => OutlinedButton.icon(
        onPressed: action,
        icon: leading,
        label: label,
        style: OutlinedButton.styleFrom(foregroundColor: foregroundColor),
      ),
      AppButtonType.text => TextButton.icon(
        onPressed: action,
        icon: leading,
        label: label,
        style: TextButton.styleFrom(foregroundColor: foregroundColor),
      ),
    };

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}
