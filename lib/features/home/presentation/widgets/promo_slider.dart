import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/images/rounded_image.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/features/bottom_nav_bar/cubits/navigation_cubit/navigation_menu_cubit.dart';
import 'package:yas_martix/features/home/presentation/widgets/promo_slider_indicator.dart';

/// Home banners. One full-width banner on phones; on wider screens the
/// height is capped and several banners show side by side, all at 16:9.
class PromoSlider extends StatelessWidget {
  final List<String> banners;

  const PromoSlider({super.key, required this.banners});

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
              items: banners.map((url) => RoundedImage(imageURL: url)).toList(),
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
