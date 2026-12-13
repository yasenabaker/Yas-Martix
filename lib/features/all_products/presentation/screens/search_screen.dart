import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/features/all_products/presentation/widgets/search_results.dart';

/// Searches product titles and brand names as the user types.
/// The query is UI-only state, so a StatefulWidget is enough.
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
            /// Search Field
            TextField(
              autofocus: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Iconsax.search_normal),
                hintText: "Product or brand, e.g. Nike",
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: YSizes.spaceBtwSections),

            /// Results
            Expanded(child: SearchResults(query: _query)),
          ],
        ),
      ),
    );
  }
}
