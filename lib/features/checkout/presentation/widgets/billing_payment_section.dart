import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';

extension PaymentMethodInfo on PaymentMethod {
  String get label => switch (this) {
    PaymentMethod.payPal => "PayPal",
    PaymentMethod.googlePay => "Google Pay",
    PaymentMethod.visa => "Visa",
    PaymentMethod.applePay => "Apple Pay",
    PaymentMethod.masterCard => "Mastercard",
    PaymentMethod.creditCard => "Credit Card",
  };

  String get image => switch (this) {
    PaymentMethod.payPal => YImageStrings.paypal,
    PaymentMethod.googlePay => YImageStrings.googlePay,
    PaymentMethod.visa => YImageStrings.visa,
    PaymentMethod.applePay => YImageStrings.applePay,
    PaymentMethod.masterCard => YImageStrings.masterCard,
    PaymentMethod.creditCard => YImageStrings.creditCard,
  };
}

class BillingPaymentSection extends StatelessWidget {
  const BillingPaymentSection({super.key});

  void _showPaymentMethods(BuildContext context) {
    final cubit = context.read<CheckoutCubit>();
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(YSizes.defaultSpace),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading(
                title: "Select Payment Method",
                showSectionButton: false,
              ),
              const SizedBox(height: YSizes.spaceBtwItems),
              for (final method in PaymentMethod.values)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: _PaymentLogo(method: method),
                  title: Text(method.label),
                  trailing: cubit.state.paymentMethod == method
                      ? const Icon(
                          Icons.check_circle,
                          color: YAppColors.primary,
                        )
                      : null,
                  onTap: () {
                    cubit.selectPaymentMethod(method);
                    Navigator.of(sheetContext).pop();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CheckoutCubit, CheckoutState>(
      buildWhen: (previous, current) =>
          previous.paymentMethod != current.paymentMethod,
      builder: (context, state) {
        return Column(
          children: [
            /// Payment Method
            SectionHeading(
              title: "Payment Method",
              buttonTitle: "Change",
              onPressed: () => _showPaymentMethods(context),
            ),
            const SizedBox(height: YSizes.spaceBtwItems / 2),

            Row(
              children: [
                _PaymentLogo(method: state.paymentMethod),
                const SizedBox(width: YSizes.spaceBtwItems / 2),
                Text(
                  state.paymentMethod.label,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _PaymentLogo extends StatelessWidget {
  final PaymentMethod method;

  const _PaymentLogo({required this.method});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);
    return RoundedContainer(
      width: 60,
      height: 35,
      backgroundColor: isDarkMode ? YAppColors.light : YAppColors.white,
      padding: const EdgeInsets.all(YSizes.sm),
      child: Image(image: AssetImage(method.image), fit: BoxFit.contain),
    );
  }
}
