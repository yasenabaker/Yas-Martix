import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/common/widgets/tiles/settings_menu_tile.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

/// Addresses, cart, orders, payments, coupons, notifications, privacy.
class AccountSettingsSection extends StatelessWidget {
  const AccountSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    void open(String route) =>
        YHelperFunctions.navigateToScreen(context, route);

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
          title: "Payment Methods",
          subTitle: "The ways you can pay at checkout",
          icon: Iconsax.card,
          onTap: () => open(AppRoutes.paymentMethods),
        ),
        SettingsMenuTile(
          title: "My Coupons",
          subTitle: "Promo codes you used and how to apply one",
          icon: Iconsax.discount_shape,
          onTap: () => open(AppRoutes.myCoupons),
        ),
        SettingsMenuTile(
          title: "Notifications",
          subTitle: "Choose the messages you want",
          icon: Iconsax.notification,
          onTap: () => open(AppRoutes.notifications),
        ),
        SettingsMenuTile(
          title: "Account Privacy",
          subTitle: "Your data, privacy policy and terms",
          icon: Iconsax.security_card,
          onTap: () => open(AppRoutes.accountPrivacy),
        ),
      ],
    );
  }
}
