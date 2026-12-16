import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/images/rounded_image.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/banner_model.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/features/all_products/presentation/screens/all_products_screen.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';
import 'package:yas_martix/features/bottom_nav_bar/cubits/navigation_cubit/navigation_menu_cubit.dart';
import 'package:yas_martix/features/home/presentation/widgets/promo_slider_indicator.dart';

/// Home banners. One full-width banner on phones; on wider screens the
/// height is capped and several banners show side by side, all at 16:9.
///
/// The banners come from the admin panel (Banners page); until it has
/// some, the bundled ones are shown.
class PromoSlider extends StatelessWidget {
  final List<BannerModel> banners;

  const PromoSlider({super.key, required this.banners});

  static const List<BannerModel> bundled = [
    BannerModel(image: YImageStrings.promoBanner1),
    BannerModel(image: YImageStrings.promoBanner2),
    BannerModel(image: YImageStrings.promoBanner3),
  ];

  /// Opens the banner's target, if it still exists.
  static void open(BuildContext context, BannerModel banner) {
    final catalog = context.read<CatalogCubit>().state;
    final navigator = Navigator.of(context);
    final target = banner.target;
    if (target.isEmpty || catalog is! CatalogLoaded) return;
    if (target == "all-products") {
      navigator.pushNamed(
        AppRoutes.allProducts,
        arguments: AllProductsArgs(
          title: "All Products",
          products: catalog.products,
        ),
      );
    } else if (target == "all-brands") {
      navigator.pushNamed(AppRoutes.allBrands);
    } else if (target == "search") {
      navigator.pushNamed(AppRoutes.search);
    } else if (target == "cart") {
      navigator.pushNamed(AppRoutes.cart);
    } else if (target.startsWith("brand:")) {
      final id = target.substring(6);
      for (final brand in catalog.brands) {
        if (brand.id == id) {
          navigator.pushNamed(AppRoutes.brandProducts, arguments: brand);
        }
      }
    } else if (target.startsWith("category:")) {
      final id = target.substring(9);
      for (final category in catalog.data.categories) {
        if (category.id == id) {
          navigator.pushNamed(AppRoutes.subCategories, arguments: category);
        }
      }
    }
  }

  static const double _bannerRatio = 16 / 9;
  static const double _maxHeight = 240;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NavigationMenuCubit>();

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = (width / _bannerRatio).clamp(0.0, _maxHeight);
            return CarouselSlider(
              items: [
                for (final banner in banners)
                  RoundedImage(
                    imageURL: banner.image,
                    onPressed: () => open(context, banner),
                  ),
              ],
              options: CarouselOptions(
                height: height,
                viewportFraction: (height * _bannerRatio / width).clamp(
                  0.0,
                  1.0,
                ),
                onPageChanged: (index, _) => cubit.updateIndicatorIndex(index),
              ),
            );
          },
        ),
        const SizedBox(height: YSizes.spaceBtwSections),
        PromoSliderIndicator(count: banners.length),
      ],
    );
  }
}
