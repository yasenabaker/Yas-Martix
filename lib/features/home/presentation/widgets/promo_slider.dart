import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/features/bottom_nav_bar/cubits/navigation_cubit/navigation_menu_cubit.dart';

import '../../../../core/common/widgets/containers/circular_container.dart';
import '../../../../core/common/widgets/images/rounded_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/sizes.dart';

class PromoSlider extends StatelessWidget {
  final List<String> banners;
  const PromoSlider({super.key, required this.banners});

  @override
  Widget build(BuildContext context) {
    final cubit = BlocProvider.of<NavigationMenuCubit>(context);

    return Column(
      children: [
        CarouselSlider(
          /// Rounded Images
          items: banners.map((url) => RoundedImage(imageURL: url)).toList(),
          options: CarouselOptions(
            onPageChanged: (index, _) => cubit.updateIndicatorIndex(index),
            viewportFraction: 1,
          ),
        ),
        const SizedBox(height: YSizes.spaceBtwSections),

        /// Indicator
        BlocBuilder<NavigationMenuCubit, NavigationMenuState>(
          buildWhen: (previous, current) => current is IndexUpdated,
          builder: (context, state) {
            if (state is IndexUpdated) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < 3; i++)
                    CircularContainer(
                      width: 20,
                      height: 4,
                      backgroundColor: state.index == i
                          ? YAppColors.primary
                          : YAppColors.grey,
                      margin: EdgeInsets.only(right: 10),
                    ),
                ],
              );
            }
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < 3; i++)
                  CircularContainer(
                    width: 20,
                    height: 4,
                    backgroundColor: i == 0
                        ? YAppColors.primary
                        : YAppColors.grey,
                    margin: EdgeInsets.only(right: 10),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
