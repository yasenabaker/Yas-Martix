import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// Coloured snackbars for success, warning and error messages
/// (the course's TLoaders). While a request runs, the screen's own
/// [AppButton] shows a spinner instead of the course's full-screen loader,
/// so the rest of the page stays visible.
class YLoaders {
  YLoaders._();

  static void success(BuildContext context, String title, {String? message}) =>
      _show(context, title, message, YAppColors.success, Iconsax.tick_circle);

  static void warning(BuildContext context, String title, {String? message}) =>
      _show(context, title, message, YAppColors.warning, Iconsax.warning_2);

  static void error(BuildContext context, String title, {String? message}) =>
      _show(context, title, message, YAppColors.error, Iconsax.close_circle);

  static void _show(
    BuildContext context,
    String title,
    String? message,
    Color color,
    IconData icon,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: color,
          duration: const Duration(seconds: 3),
          content: Row(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: YSizes.spaceBtwItems),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (message != null && message.isNotEmpty)
                      Text(
                        message,
                        style: const TextStyle(color: Colors.white),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  }
}
