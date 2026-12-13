import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/features/home/presentation/widgets/home_header.dart';
import 'package:yas_martix/features/home/presentation/widgets/home_popular_products.dart';
import 'package:yas_martix/features/home/presentation/widgets/promo_slider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            /// Header Section
            HomeHeader(),

            /// Body Section
            Padding(
              padding: EdgeInsets.all(YSizes.defaultSpace),
              child: Column(
                children: [
                  /// Slider
                  PromoSlider(
                    banners: [
                      YImageStrings.promoBanner1,
                      YImageStrings.promoBanner2,
                      YImageStrings.promoBanner3,
                    ],
                  ),
                  SizedBox(height: YSizes.spaceBtwSections),

                  /// Popular Products
                  HomePopularProducts(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
