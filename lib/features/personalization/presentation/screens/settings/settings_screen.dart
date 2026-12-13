import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';
import 'package:yas_martix/features/store/cubits/catalog_cubit/catalog_cubit.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/common/widgets/tiles/settings_menu_tile.dart';
import 'package:yas_martix/core/common/widgets/tiles/user_profile_tile.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

import '../../../../../core/common/widgets/app_bar/custom_app_bar.dart';
import '../../../../../core/common/widgets/containers/primary_header_container.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/sizes.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _geolocation = true;
  bool _safeMode = false;
  bool _hdImages = false;

  void _comingSoon(String feature) => YHelperFunctions.showSnackBar(
    context,
    "$feature is coming in the next version",
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            /// App Bar
            PrimaryHeaderContainer(
              child: Column(
                children: [
                  /// App Bar
                  CustomAppBar(
                    title: Text(
                      "Account",
                      style: Theme.of(context).textTheme.headlineMedium!.apply(
                        color: YAppColors.white,
                      ),
                    ),
                  ),

                  /// User Profile Card
                  UserProfileTile(),
                  const SizedBox(height: YSizes.spaceBtwSections),
                ],
              ),
            ),

            /// Body
            Padding(
              padding: const EdgeInsets.all(YSizes.defaultSpace),
              child: Column(
                children: [
                  /// Account Settings
                  const SectionHeading(
                    title: "Account Settings",
                    showSectionButton: false,
                  ),
                  const SizedBox(height: YSizes.spaceBtwItems),

                  SettingsMenuTile(
                    title: "My Addresses",
                    subTitle: "Set shopping delivery address",
                    icon: Iconsax.safe_home,
                    onTap: () => YHelperFunctions.navigateToScreen(
                      context,
                      AppRoutes.address,
                    ),
                  ),
                  SettingsMenuTile(
                    title: "My Cart",
                    subTitle: "Add, remove product and move to checkout",
                    icon: Iconsax.shopping_cart,
                    onTap: () => YHelperFunctions.navigateToScreen(
                      context,
                      AppRoutes.cart,
                    ),
                  ),
                  SettingsMenuTile(
                    title: "My Orders",
                    subTitle: "In-progress and completed orders",
                    icon: Iconsax.bag_tick,
                    onTap: () => YHelperFunctions.navigateToScreen(
                      context,
                      AppRoutes.order,
                    ),
                  ),
                  SettingsMenuTile(
                    title: "Bank Account",
                    subTitle: "Withdraw balance to registered bank account",
                    icon: Iconsax.bank,
                    onTap: () => _comingSoon("Bank Account"),
                  ),
                  SettingsMenuTile(
                    title: "My Coupons",
                    subTitle: "List of all the discounted coupons",
                    icon: Iconsax.discount_shape,
                    onTap: () => _comingSoon("My Coupons"),
                  ),
                  SettingsMenuTile(
                    title: "Notifications",
                    subTitle: "Set any kind of notifications message",
                    icon: Iconsax.notification,
                    onTap: () => _comingSoon("Notifications"),
                  ),
                  SettingsMenuTile(
                    title: "Account Privacy",
                    subTitle: "Manage data usage and connected accounts",
                    icon: Iconsax.security_card,
                    onTap: () => _comingSoon("Account Privacy"),
                  ),

                  /// App Settings
                  const SizedBox(height: YSizes.spaceBtwSections),
                  const SectionHeading(
                    title: "App Settings",
                    showSectionButton: false,
                  ),
                  const SizedBox(height: YSizes.spaceBtwItems),
                  SettingsMenuTile(
                    title: "Load Data",
                    subTitle: "Reload the store catalogue",
                    icon: Iconsax.document_upload,
                    onTap: () {
                      context.read<CatalogCubit>().loadCatalog();
                      YHelperFunctions.showSnackBar(
                        context,
                        "Store catalogue reloaded",
                      );
                    },
                  ),
                  SettingsMenuTile(
                    title: "Geolocation",
                    subTitle: "Set recommendation based on location",
                    icon: Iconsax.location,
                    onTap: () => setState(() => _geolocation = !_geolocation),
                    trailing: Switch(
                      value: _geolocation,
                      onChanged: (value) =>
                          setState(() => _geolocation = value),
                    ),
                  ),
                  SettingsMenuTile(
                    title: "Safe Mode",
                    subTitle: "Search result is safe for all apps",
                    icon: Iconsax.security_user,
                    onTap: () => setState(() => _safeMode = !_safeMode),
                    trailing: Switch(
                      value: _safeMode,
                      onChanged: (value) => setState(() => _safeMode = value),
                    ),
                  ),
                  SettingsMenuTile(
                    title: "HD Image Quality",
                    subTitle: "Set image quality to be seen",
                    icon: Iconsax.image,
                    onTap: () => setState(() => _hdImages = !_hdImages),
                    trailing: Switch(
                      value: _hdImages,
                      onChanged: (value) => setState(() => _hdImages = value),
                    ),
                  ),

                  /// Logout Button
                  const SizedBox(height: YSizes.spaceBtwSections),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        context.read<AuthCubit>().logout();
                        YHelperFunctions.navigateAndRemoveUntil(
                          context,
                          AppRoutes.loginScreen,
                        );
                      },
                      child: Text("Logout"),
                    ),
                  ),
                  const SizedBox(height: YSizes.spaceBtwSections * 2.5),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
