import 'package:flutter/material.dart';
import 'package:yas_martix/core/extensions/responsive_extension.dart';
import 'package:yas_martix/core/common/widgets/image_text_widgets/vertical_image_text.dart';
import 'package:yas_martix/core/common/widgets/layouts/catalog_builder.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

class HomeCategories extends StatelessWidget {
  const HomeCategories({super.key});

  @override
  Widget build(BuildContext context) {
    return CatalogBuilder(
      builder: (context, catalog) {
        final categories = catalog.categories;
        return SizedBox(
          height: context.textAwareHeight(fixed: 64, text: 18),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: categories.length,
            scrollDirection: Axis.horizontal,
            itemBuilder: (_, index) {
              final category = categories[index];
              return VerticalImageText(
                image: category.image,
                title: category.name,
                onTap: () => YHelperFunctions.navigateToScreen(
                  context,
                  AppRoutes.subCategories,
                  arguments: category,
                ),
              );
            },
          ),
        );
      },
    );
  }
}
