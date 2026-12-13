import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';
import 'package:yas_martix/features/checkout/presentation/widgets/billing_address_section.dart';
import 'package:yas_martix/features/checkout/presentation/widgets/billing_amount_section.dart';
import 'package:yas_martix/features/checkout/presentation/widgets/billing_payment_section.dart';

/// Bordered card with the bill, the payment method and the address.
class BillingDetailsCard extends StatelessWidget {
  final CheckoutSummary summary;

  const BillingDetailsCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return RoundedContainer(
      showBorder: true,
      padding: const EdgeInsets.all(YSizes.md),
      backgroundColor: isDarkMode ? YAppColors.black : YAppColors.white,
      child: Column(
        children: [
          /// Pricing
          BillingAmountSection(summary: summary),
          const SizedBox(height: YSizes.spaceBtwItems),

          /// Divider
          const Divider(),
          const SizedBox(height: YSizes.spaceBtwItems),

          /// Payment Methods
          const BillingPaymentSection(),
          const SizedBox(height: YSizes.spaceBtwItems),

          /// Address
          const BillingAddressSection(),
          const SizedBox(height: YSizes.spaceBtwItems),
        ],
      ),
    );
  }
}
