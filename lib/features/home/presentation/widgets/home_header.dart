import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/containers/primary_header_container.dart';
import 'package:yas_martix/core/common/widgets/containers/search_container.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/home/presentation/widgets/home_app_bar.dart';
import 'package:yas_martix/features/home/presentation/widgets/home_categories.dart';

/// Blue header: greeting, search bar and the categories row.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return PrimaryHeaderContainer(
      child: Column(
        children: [
          /// -- App Bar
          const HomeAppBar(),
          const SizedBox(height: YSizes.spaceBtwSections),

          /// -- Search Bar
          SearchContainer(
            text: "Search in Store",
            onTap: () =>
                YHelperFunctions.navigateToScreen(context, AppRoutes.search),
          ),
          const SizedBox(height: YSizes.spaceBtwSections),

          /// -- Categories
          const Padding(
            padding: EdgeInsets.only(left: YSizes.defaultSpace),
            child: Column(
              children: [
                SectionHeading(
                  title: "Popular Categories",
                  showSectionButton: false,
                  textColor: YAppColors.white,
                ),
                SizedBox(height: YSizes.spaceBtwItems),
                HomeCategories(),
                SizedBox(height: YSizes.spaceBtwSections),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
