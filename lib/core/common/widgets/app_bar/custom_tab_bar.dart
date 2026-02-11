import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/utils/device/device_utility.dart';

class CustomTabBar extends StatelessWidget implements PreferredSizeWidget {
  final List<Widget> tabs;
  
  const CustomTabBar({super.key, required this.tabs});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return TabBar(
      tabs: tabs,
      isScrollable: true,
      indicatorColor: YAppColors.primary,
      unselectedLabelColor: YAppColors.darkGrey,
      labelColor: isDarkMode ? YAppColors.white : YAppColors.black,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(YDeviceUtils.getAppBarHeight());
}
