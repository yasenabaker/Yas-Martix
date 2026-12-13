import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/empty_state/empty_state.dart';
import 'package:yas_martix/core/common/widgets/layouts/catalog_builder.dart';
import 'package:yas_martix/core/common/widgets/layouts/grid_layout.dart';
import 'package:yas_martix/core/common/widgets/products/products_cart/vertical_product_card.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// Searches product titles and brand names as the user types.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text("Search", style: Theme.of(context).textTheme.headlineSmall),
      ),
      body: Padding(
        padding: const EdgeInsets.all(YSizes.defaultSpace),
        child: Column(
          children: [
            TextField(
              autofocus: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Iconsax.search_normal),
                hintText: "Product or brand, e.g. Nike",
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: YSizes.spaceBtwSections),
            Expanded(
              child: CatalogBuilder(
                builder: (context, catalog) {
                  if (_query.trim().isEmpty) {
                    return const EmptyState(
                      icon: Iconsax.search_normal,
                      title: "What are you looking for?",
                      subTitle: "Type a product name or a brand.",
                    );
                  }
                  final results = catalog.search(_query);
                  if (results.isEmpty) {
                    return EmptyState(
                      icon: Iconsax.search_status,
                      title: "No results",
                      subTitle:
                          "Nothing matches \"$_query\". Try another word.",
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
