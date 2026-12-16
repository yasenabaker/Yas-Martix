import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/common/widgets/images/app_picture.dart';
import 'package:yas_martix/core/common/widgets/layouts/page_body.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/extensions/payment_method_extension.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

/// The ways to pay at checkout. Card details are never stored in the app.
class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dark = YHelperFunctions.isDarkMode(context);
    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text("Payment Methods", style: textTheme.headlineSmall),
      ),
      body: PageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "You choose how to pay at checkout. We accept:",
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: YSizes.spaceBtwItems),
            for (final method in PaymentMethod.values)
              Padding(
                padding: const EdgeInsets.only(bottom: YSizes.sm),
                child: RoundedContainer(
                  showBorder: true,
                  padding: const EdgeInsets.all(YSizes.md),
                  backgroundColor: dark ? YAppColors.dark : YAppColors.white,
                  child: Row(
                    children: [
                      RoundedContainer(
                        width: 60,
                        height: 40,
                        padding: const EdgeInsets.all(YSizes.xs),
                        backgroundColor: YAppColors.light,
                        child: AppPicture(method.image),
                      ),
                      const SizedBox(width: YSizes.spaceBtwItems),
                      Expanded(
                        child: Text(method.label, style: textTheme.titleMedium),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: YSizes.spaceBtwItems),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Iconsax.shield_tick, color: YAppColors.success),
                const SizedBox(width: YSizes.sm),
                Expanded(
                  child: Text(
                    "Your card details are never saved on your phone or "
                    "in your account.",
                    style: textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
