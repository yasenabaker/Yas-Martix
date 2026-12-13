import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/common/widgets/products/cart/coupon_code.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/cart/presentation/widgets/cart_items.dart';
import 'package:yas_martix/features/checkout/presentation/widgets/billing_address_section.dart';
import 'package:yas_martix/features/checkout/presentation/widgets/billing_amount_section.dart';
import 'package:yas_martix/features/checkout/presentation/widgets/billing_payment_section.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(
          "Order Review",
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(YSizes.defaultSpace),
          child: Column(
            children: [
              /// -- Product List
              const CartItems(showAddRemoveButton: false),
              const SizedBox(height: YSizes.spaceBtwSections),

              /// -- Coupon TextField
              const CouponCode(),
              const SizedBox(height: YSizes.spaceBtwSections),

              /// -- Billing Section
              RoundedContainer(
                showBorder: true,
                padding: EdgeInsets.all(YSizes.md),
                backgroundColor: isDarkMode
                    ? YAppColors.black
                    : YAppColors.white,
                child: Column(
                  children: const [
                    /// Pricing
                    BillingAmountSection(),
                    SizedBox(height: YSizes.spaceBtwItems),

                    /// Divider
                    Divider(),
                    SizedBox(height: YSizes.spaceBtwItems),

                    /// Payment Methods
                    BillingPaymentSection(),
                    SizedBox(height: YSizes.spaceBtwItems),

                    /// Address
                    BillingAddressSection(),
                    SizedBox(height: YSizes.spaceBtwItems),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      /// Checkout Button
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(YSizes.defaultSpace),
        child: ElevatedButton(
          onPressed: () => YHelperFunctions.navigateToScreen(
            context,
            AppRoutes.successScreen,
          ),
          child: Text("Checkout \$256.0"),
        ),
      ),
    );
  }
}
