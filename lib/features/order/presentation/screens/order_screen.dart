import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/empty_state/empty_state.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/features/order/cubits/order_cubit/order_cubit.dart';
import 'package:yas_martix/features/order/presentation/widgets/orders_list.dart';

class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      /// Appbar
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(
          "My Orders",
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),

      /// Body
      body: BlocBuilder<OrderCubit, OrderState>(
        builder: (context, state) {
          if (state.orders.isEmpty) {
            return EmptyState(
              icon: Iconsax.bag_tick,
              title: "No orders yet",
              subTitle: "When you place an order it will appear here.",
              buttonText: "Start Shopping",
              onPressed: () => Navigator.of(context).pop(),
            );
          }
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(YSizes.defaultSpace),
              child: OrdersList(orders: state.orders),
            ),
          );
        },
      ),
    );
  }
}
