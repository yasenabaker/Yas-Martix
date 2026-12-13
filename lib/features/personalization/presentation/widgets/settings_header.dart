import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/containers/primary_header_container.dart';
import 'package:yas_martix/core/common/widgets/tiles/user_profile_tile.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// Blue header with the "Account" title and the user tile.
class SettingsHeader extends StatelessWidget {
  const SettingsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return PrimaryHeaderContainer(
      child: Column(
        children: [
          CustomAppBar(
            title: Text(
              "Account",
              style: Theme.of(
                context,
              ).textTheme.headlineMedium!.apply(color: YAppColors.white),
            ),
          ),
          const UserProfileTile(),
          const SizedBox(height: YSizes.spaceBtwSections),
        ],
      ),
    );
  }
}
