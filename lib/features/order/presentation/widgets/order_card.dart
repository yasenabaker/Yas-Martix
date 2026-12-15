import 'package:flutter/material.dart';
import 'package:yas_martix/core/extensions/price_extension.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

import '../../../../core/common/widgets/containers/rounded_container.dart';

class OrderCard extends StatelessWidget {
  final OrderModel order;

  const OrderCard({super.key, required this.order});

  String get _statusLabel => switch (order.status) {
    OrderStatus.pending => "Pending",
    OrderStatus.processing => "Processing",
    OrderStatus.shipped => "Shipped",
    OrderStatus.delivered => "Delivered",
    OrderStatus.cancelled => "Cancelled",
  };

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return RoundedContainer(
      showBorder: true,
      padding: const EdgeInsets.all(YSizes.md),
      backgroundColor: isDarkMode ? YAppColors.dark : YAppColors.light,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// -- Row 1
          Row(
            children: [
              ///1- Icon
              const Icon(Iconsax.ship),
              const SizedBox(width: YSizes.spaceBtwItems / 2),

              ///2- Status & Date
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _statusLabel,
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        color: YAppColors.primary,
                      ),
                    ),
                    Text(
                      YHelperFunctions.getFormattedDate(
                        order.orderDate,
                        format: "dd MMM yyyy",
                      ),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),

              /// 3- Icon
              Text(
                order.total.asPrice,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: YSizes.spaceBtwItems),

          /// Row 2
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    ///1- Icon
                    const Icon(Iconsax.tag),
                    const SizedBox(width: YSizes.spaceBtwItems / 2),

                    ///2- Status & Date
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Order",
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          Text(
                            "[${order.number}]",
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Row(
                  children: [
                    ///1- Icon
                    const Icon(Iconsax.calendar),
                    const SizedBox(width: YSizes.spaceBtwItems / 2),

                    ///2- Status & Date
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Delivery by",
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          Text(
                            YHelperFunctions.getFormattedDate(
                              order.deliveryDate,
                              format: "dd MMM yyyy",
                            ),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
