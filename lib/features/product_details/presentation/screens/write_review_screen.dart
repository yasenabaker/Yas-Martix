import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/review_product_header.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/write_review_form.dart';

class WriteReviewScreen extends StatelessWidget {
  final ProductModel product;

  const WriteReviewScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(
          "Write a Review",
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(YSizes.defaultSpace),
          child: Column(
            children: [
              ReviewProductHeader(product: product),
              const SizedBox(height: YSizes.spaceBtwSections),
              const Divider(),
              const SizedBox(height: YSizes.spaceBtwItems),
              WriteReviewForm(product: product),
            ],
          ),
        ),
      ),
    );
  }
}
