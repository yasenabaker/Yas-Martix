import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/extensions/payment_method_extension.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';
import 'package:yas_martix/features/checkout/presentation/widgets/payment_method_logo.dart';
import 'package:yas_martix/features/checkout/presentation/widgets/payment_methods_bottom_sheet.dart';

class BillingPaymentSection extends StatelessWidget {
  const BillingPaymentSection({super.key});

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
              onPressed: () => PaymentMethodsBottomSheet.show(context),
            ),
            const SizedBox(height: YSizes.spaceBtwItems / 2),

            Row(
              children: [
                PaymentMethodLogo(method: state.paymentMethod),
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
