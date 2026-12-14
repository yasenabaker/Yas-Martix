import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/core/common/widgets/containers/circular_container.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/features/bottom_nav_bar/cubits/navigation_cubit/navigation_menu_cubit.dart';

/// The dots under the home banners; the current one is highlighted.
class PromoSliderIndicator extends StatelessWidget {
  final int count;

  const PromoSliderIndicator({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationMenuCubit, NavigationMenuState>(
      buildWhen: (previous, current) => current is IndexUpdated,
      builder: (context, state) {
        final current = state is IndexUpdated ? state.index : 0;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < count; i++)
              CircularContainer(
                width: 20,
                height: 4,
                backgroundColor: i == current
                    ? YAppColors.primary
                    : YAppColors.grey,
                margin: const EdgeInsets.only(right: 10),
              ),
          ],
        );
      },
    );
  }
}
