import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/features/cart/cubits/cart_cubit/cart_cubit.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';

/// Promo code field; the codes are made on the admin's Coupons page.
class CouponCode extends StatefulWidget {
  const CouponCode({super.key});

  @override
  State<CouponCode> createState() => _CouponCodeState();
}

class _CouponCodeState extends State<CouponCode> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);
    final cubit = context.read<CheckoutCubit>();

    return BlocBuilder<CheckoutCubit, CheckoutState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RoundedContainer(
              showBorder: true,
              backgroundColor: isDarkMode ? YAppColors.dark : YAppColors.white,
              padding: const EdgeInsets.only(
                bottom: YSizes.sm,
                top: YSizes.sm,
                right: YSizes.sm,
                left: YSizes.md,
              ),
              child: Row(
                children: [
                  /// Text Field
                  Flexible(
                    child: TextFormField(
                      controller: _controller,
                      enabled: !state.hasCoupon,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        hintText: state.hasCoupon
                            ? state.couponCode
                            : "Have a promo code? Enter here",
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                      ),
                    ),
                  ),

                  /// Apply / Remove Button
                  SizedBox(
                    width: 90,
                    child: ElevatedButton(
                      onPressed: state.isCheckingCoupon
                          ? null
                          : () {
                              if (state.hasCoupon) {
                                cubit.removeCoupon();
                                _controller.clear();
                              } else if (_controller.text.trim().isNotEmpty) {
                                cubit.applyCoupon(
                                  _controller.text,
                                  subtotal: context
                                      .read<CartCubit>()
                                      .state
                                      .subtotal,
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        foregroundColor: isDarkMode
                            ? YAppColors.white
                            : YAppColors.black,
                        backgroundColor: Colors.grey.withAlpha(20),
                        side: BorderSide(color: Colors.grey.withAlpha(10)),
                        padding: EdgeInsets.zero,
                      ),
                      child: Text(state.hasCoupon ? "Remove" : "Apply"),
                    ),
                  ),
                ],
              ),
            ),
            if (state.couponMessage.isNotEmpty) ...[
              const SizedBox(height: YSizes.xs),
              Text(
                state.couponMessage,
                style: Theme.of(context).textTheme.labelMedium!.apply(
                  color: state.hasCoupon ? YAppColors.success : YAppColors.red,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
