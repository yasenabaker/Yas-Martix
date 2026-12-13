import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/empty_state/empty_state.dart';
import 'package:yas_martix/core/common/widgets/layouts/catalog_builder.dart';
import 'package:yas_martix/core/common/widgets/layouts/grid_layout.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/vertical_product_card.dart';

/// Shows a hint, "no results", or the matching products for [query].
class SearchResults extends StatelessWidget {
  final String query;

  const SearchResults({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    return CatalogBuilder(
      builder: (context, catalog) {
        if (query.trim().isEmpty) {
          return const EmptyState(
            icon: Iconsax.search_normal,
            title: "What are you looking for?",
            subTitle: "Type a product name or a brand.",
          );
        }

        final results = catalog.search(query);
        if (results.isEmpty) {
          return EmptyState(
            icon: Iconsax.search_status,
            title: "No results",
            subTitle: "Nothing matches \"$query\". Try another word.",
          );
        }

        return SingleChildScrollView(
          child: GridLayout(
            itemCount: results.length,
            itemBuilder: (_, index) =>
                VerticalProductCard(product: results[index]),
          ),
        );
      },
    );
  }
}
