import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/extensions/payment_method_extension.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';
import 'package:yas_martix/features/checkout/presentation/widgets/payment_method_logo.dart';

/// Lets the user pick a payment method. Closes itself after a choice.
class PaymentMethodsBottomSheet extends StatelessWidget {
  final CheckoutCubit cubit;

  const PaymentMethodsBottomSheet({super.key, required this.cubit});

  /// The sheet is opened from a new route, so the cubit is passed in.
  static Future<void> show(BuildContext context) {
    final cubit = context.read<CheckoutCubit>();
    return showModalBottomSheet<void>(
      context: context,
      builder: (_) => PaymentMethodsBottomSheet(cubit: cubit),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = cubit.state.paymentMethod;

    return SafeArea(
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
                leading: PaymentMethodLogo(method: method),
                title: Text(method.label),
                trailing: selected == method
                    ? const Icon(Icons.check_circle, color: YAppColors.primary)
                    : null,
                onTap: () {
                  cubit.selectPaymentMethod(method);
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
      ),
    );
  }
}
