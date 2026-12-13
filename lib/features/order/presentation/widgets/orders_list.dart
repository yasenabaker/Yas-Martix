import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/order_model.dart';
import 'package:yas_martix/features/order/presentation/widgets/order_card.dart';

class OrdersList extends StatelessWidget {
  final List<OrderModel> orders;

  const OrdersList({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: orders.length,
      separatorBuilder: (_, index) =>
          const SizedBox(height: YSizes.spaceBtwItems),
      itemBuilder: (_, index) => OrderCard(order: orders[index]),
    );
  }
}
