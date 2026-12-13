import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/layouts/grid_layout.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/vertical_product_card.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/product_model.dart';

enum ProductSort { name, higherPrice, lowerPrice, sale, popularity }

extension on ProductSort {
  String get label => switch (this) {
    ProductSort.name => "Name",
    ProductSort.higherPrice => "Higher Price",
    ProductSort.lowerPrice => "Lower Price",
    ProductSort.sale => "Biggest Discount",
    ProductSort.popularity => "Popularity",
  };
}

/// Product grid with a sort dropdown.
/// The sort choice is UI-only state, so a StatefulWidget is enough here.
class SortableProducts extends StatefulWidget {
  final List<ProductModel> products;

  const SortableProducts({super.key, required this.products});

  @override
  State<SortableProducts> createState() => _SortableProductsState();
}

class _SortableProductsState extends State<SortableProducts> {
  ProductSort _sort = ProductSort.popularity;

  List<ProductModel> get _sortedProducts {
    final products = [...widget.products];
    switch (_sort) {
      case ProductSort.name:
        products.sort((a, b) => a.title.compareTo(b.title));
      case ProductSort.higherPrice:
        products.sort((a, b) => b.finalPrice.compareTo(a.finalPrice));
      case ProductSort.lowerPrice:
        products.sort((a, b) => a.finalPrice.compareTo(b.finalPrice));
      case ProductSort.sale:
        products.sort(
          (a, b) => b.discountPercentage.compareTo(a.discountPercentage),
        );
      case ProductSort.popularity:
        products.sort((a, b) => b.reviewsCount.compareTo(a.reviewsCount));
    }
    return products;
  }

  @override
  Widget build(BuildContext context) {
    final products = _sortedProducts;

    return Column(
      children: [
        /// DropDown
        DropdownButtonFormField<ProductSort>(
          initialValue: _sort,
          decoration: const InputDecoration(prefixIcon: Icon(Iconsax.sort)),
          items: ProductSort.values
              .map(
                (option) =>
                    DropdownMenuItem(value: option, child: Text(option.label)),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) setState(() => _sort = value);
          },
        ),
        const SizedBox(height: YSizes.spaceBtwSections),

        /// Products
        GridLayout(
          itemCount: products.length,
          itemBuilder: (_, index) =>
              VerticalProductCard(product: products[index]),
        ),
      ],
    );
  }
}
