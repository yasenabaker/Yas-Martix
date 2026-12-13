import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/common/widgets/tiles/settings_menu_tile.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

/// Addresses, cart, orders and the items planned for the next version.
class AccountSettingsSection extends StatelessWidget {
  const AccountSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    void open(String route) =>
        YHelperFunctions.navigateToScreen(context, route);
    void comingSoon(String feature) => YHelperFunctions.showSnackBar(
      context,
      "$feature is coming in the next version",
    );

    return Column(
      children: [
        const SectionHeading(
          title: "Account Settings",
          showSectionButton: false,
        ),
        const SizedBox(height: YSizes.spaceBtwItems),

        SettingsMenuTile(
          title: "My Addresses",
          subTitle: "Set shopping delivery address",
          icon: Iconsax.safe_home,
          onTap: () => open(AppRoutes.address),
        ),
        SettingsMenuTile(
          title: "My Cart",
          subTitle: "Add, remove product and move to checkout",
          icon: Iconsax.shopping_cart,
          onTap: () => open(AppRoutes.cart),
        ),
        SettingsMenuTile(
          title: "My Orders",
          subTitle: "In-progress and completed orders",
          icon: Iconsax.bag_tick,
          onTap: () => open(AppRoutes.order),
        ),
        SettingsMenuTile(
          title: "Bank Account",
          subTitle: "Withdraw balance to registered bank account",
          icon: Iconsax.bank,
          onTap: () => comingSoon("Bank Account"),
        ),
        SettingsMenuTile(
          title: "My Coupons",
          subTitle: "List of all the discounted coupons",
          icon: Iconsax.discount_shape,
          onTap: () => comingSoon("My Coupons"),
        ),
        SettingsMenuTile(
          title: "Notifications",
          subTitle: "Set any kind of notifications message",
          icon: Iconsax.notification,
          onTap: () => comingSoon("Notifications"),
        ),
        SettingsMenuTile(
          title: "Account Privacy",
          subTitle: "Manage data usage and connected accounts",
          icon: Iconsax.security_card,
          onTap: () => comingSoon("Account Privacy"),
        ),
      ],
    );
  }
}
