import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/features/product_details/cubits/reviews_cubit/reviews_cubit.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

class RatingAndShare extends StatelessWidget {
  final ProductModel product;

  const RatingAndShare({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final summary = context.watch<ReviewsCubit>().state.summaryFor(product);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        /// Rating
        Row(
          children: [
            const Icon(Iconsax.star5, color: Colors.amber, size: 24),
            const SizedBox(width: YSizes.spaceBtwItems / 2),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: summary.rating.toStringAsFixed(1),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  TextSpan(text: " (${summary.count})"),
                ],
              ),
            ),
          ],
        ),

        /// Share Button: copies a short product description to the clipboard
        IconButton(
          onPressed: () async {
            await Clipboard.setData(
              ClipboardData(
                text:
                    "${product.title} for \$${product.finalPrice.toStringAsFixed(0)} on Yas-Martix",
              ),
            );
            if (context.mounted) {
              YHelperFunctions.showSnackBar(
                context,
                "Product details copied to clipboard",
              );
            }
          },
          icon: const Icon(Icons.share, size: YSizes.iconsMd),
        ),
      ],
    );
  }
}
