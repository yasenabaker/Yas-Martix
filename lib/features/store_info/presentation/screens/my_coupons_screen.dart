import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/common/widgets/layouts/page_body.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/extensions/price_extension.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/features/order/cubits/order_cubit/order_cubit.dart';

/// The promo codes the customer has used, with what each saved, and how
/// to use a new one. (The store's codes are private: a customer only
/// learns them from the store, so they can't be listed here.)
class MyCouponsScreen extends StatelessWidget {
  const MyCouponsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dark = YHelperFunctions.isDarkMode(context);
    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text("My Coupons", style: textTheme.headlineSmall),
      ),
      body: BlocBuilder<OrderCubit, OrderState>(
        builder: (context, state) {
          final used = <String, (int, double)>{};
          for (final o in state.orders) {
            if (o.couponCode.isEmpty) continue;
            final (times, saved) = used[o.couponCode] ?? (0, 0.0);
            used[o.couponCode] = (times + 1, saved + o.discount);
          }
          return PageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RoundedContainer(
                  padding: const EdgeInsets.all(YSizes.md),
                  backgroundColor: YAppColors.primary.withValues(alpha: 0.1),
                  child: Row(
                    children: [
                      const Icon(
                        Iconsax.ticket_discount,
                        color: YAppColors.primary,
                      ),
                      const SizedBox(width: YSizes.spaceBtwItems),
                      Expanded(
                        child: Text(
                          "Got a promo code? Type it at checkout and tap Apply. "
                          "The discount shows before you confirm.",
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: YSizes.spaceBtwSections),
                Text("Codes you used", style: textTheme.titleMedium),
                const SizedBox(height: YSizes.spaceBtwItems),
                if (used.isEmpty)
                  Text(
                    "You haven't used a promo code yet.",
                    style: textTheme.bodyMedium,
                  )
                else
                  for (final MapEntry(key: code, value: (times, saved))
                      in used.entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: YSizes.sm),
                      child: RoundedContainer(
                        showBorder: true,
                        padding: const EdgeInsets.all(YSizes.md),
                        backgroundColor: dark
                            ? YAppColors.dark
                            : YAppColors.white,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(code, style: textTheme.titleMedium),
                                  Text(
                                    "Used on $times ${times == 1 ? "order" : "orders"}",
                                    style: textTheme.labelMedium,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              "Saved ${saved.asPrice}",
                              style: textTheme.titleSmall!.copyWith(
                                color: YAppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}
