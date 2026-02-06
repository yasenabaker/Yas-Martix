import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/features/order/presentation/widgets/order_card.dart';

class OrdersList extends StatelessWidget {
  const OrdersList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: 4,
      separatorBuilder: (_, index) =>
          const SizedBox(height: YSizes.spaceBtwItmes),
      itemBuilder: (_, index) => const OrderCard(),
    );
  }
}
