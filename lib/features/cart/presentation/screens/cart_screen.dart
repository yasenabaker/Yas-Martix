import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/features/cart/presentation/widgets/cart_item.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text("Cart", style: Theme.of(context).textTheme.headlineSmall),
      ),

      body: Padding(
        padding: const EdgeInsets.all(YSizes.defaultSpace),
        child: ListView.separated(
          shrinkWrap: true,
          separatorBuilder: (_, _) =>
              const SizedBox(height: YSizes.spaceBtwSections),
          itemCount: 10,
          itemBuilder: (_, index) {
            return const CartItem();
          },
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(YSizes.defaultSpace),
        child: ElevatedButton(
          onPressed: () {},
          child: Text("Checkout \$256.0"),
        ),
      ),
    );
  }
}
