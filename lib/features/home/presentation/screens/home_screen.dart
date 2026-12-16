import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/features/home/presentation/widgets/home_header.dart';
import 'package:yas_martix/features/home/presentation/widgets/home_popular_products.dart';
import 'package:yas_martix/features/home/presentation/widgets/promo_slider.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';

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
                  _Banners(),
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

/// The admin's active banners, or the bundled ones.
class _Banners extends StatelessWidget {
  const _Banners();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogCubit, CatalogState>(
      builder: (context, state) {
        final banners = state is CatalogLoaded ? state.data.banners : const [];
        return PromoSlider(
          banners: banners.isEmpty ? PromoSlider.bundled : [...banners.cast()],
        );
      },
    );
  }
}
