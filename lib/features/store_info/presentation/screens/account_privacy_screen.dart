import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/app_bar/custom_app_bar.dart';
import 'package:yas_martix/core/common/widgets/layouts/page_body.dart';
import 'package:yas_martix/core/common/widgets/tiles/settings_menu_tile.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

/// What the store keeps about the customer and where to control it.
class AccountPrivacyScreen extends StatelessWidget {
  const AccountPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    void open(String route, [Object? args]) =>
        Navigator.of(context).pushNamed(route, arguments: args);
    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text("Account Privacy", style: textTheme.headlineSmall),
      ),
      body: PageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "We keep your profile, addresses and orders to deliver your "
              "purchases. Your card details are never stored.",
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: YSizes.spaceBtwItems),
            SettingsMenuTile(
              title: "Privacy Policy",
              subTitle: "What we collect and why",
              icon: Iconsax.shield_tick,
              onTap: () => open(AppRoutes.storePage, "privacy"),
            ),
            SettingsMenuTile(
              title: "Terms of Use",
              subTitle: "The rules for using the store",
              icon: Iconsax.document_text,
              onTap: () => open(AppRoutes.storePage, "terms"),
            ),
            SettingsMenuTile(
              title: "Your Profile & Data",
              subTitle: "Edit your details or delete your account",
              icon: Iconsax.user_edit,
              onTap: () => open(AppRoutes.userProfile),
            ),
          ],
        ),
      ),
    );
  }
}
