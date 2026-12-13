import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/features/product_details/cubits/product_details_cubit/product_details_cubit.dart';
import 'package:yas_martix/features/product_details/presentation/widgets/product_choice_chip.dart';

/// Colour and size pickers. Hidden when the product has none.
class ProductAttributes extends StatelessWidget {
  const ProductAttributes({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductDetailsCubit>();
    final product = cubit.product;

    return BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (product.colors.isNotEmpty) ...[
              SectionHeading(title: "Colors", showSectionButton: false),
              const SizedBox(height: YSizes.spaceBtwItems / 2),
              Wrap(
                runSpacing: 8,
                children: product.colors
                    .map(
                      (color) => ProductChoiceChip(
                        text: color,
                        selected: color == state.selectedColor,
                        onSelected: (_) => cubit.selectColor(color),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: YSizes.spaceBtwItems),
            ],

            if (product.sizes.isNotEmpty) ...[
              SectionHeading(title: "Size", showSectionButton: false),
              const SizedBox(height: YSizes.spaceBtwItems / 2),
              Wrap(
                runSpacing: 8,
                children: product.sizes
                    .map(
                      (size) => ProductChoiceChip(
                        text: size,
                        selected: size == state.selectedSize,
                        onSelected: (_) => cubit.selectSize(size),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        );
      },
    );
  }
}
