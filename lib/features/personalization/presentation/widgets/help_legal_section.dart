import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/texts/section_heading.dart';
import 'package:yas_martix/core/common/widgets/tiles/settings_menu_tile.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/store_page.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

/// Help, shipping, privacy, terms and about: the store's own pages,
/// written in the admin panel.
class HelpLegalSection extends StatelessWidget {
  const HelpLegalSection({super.key});

  static const _pages = {
    "help": ("Questions, contact and support", Iconsax.message_question),
    "shipping": ("Delivery times, fees and returns", Iconsax.truck_fast),
    "privacy": ("How we use and protect your data", Iconsax.shield_tick),
    "terms": ("The rules for using the store", Iconsax.document_text),
    "about": ("Who we are", Iconsax.info_circle),
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SectionHeading(title: "Help & Legal", showSectionButton: false),
        const SizedBox(height: YSizes.spaceBtwItems),
        for (final id in StorePage.ids)
          SettingsMenuTile(
            title: StorePage.defaults[id]!.title,
            subTitle: _pages[id]!.$1,
            icon: _pages[id]!.$2,
            onTap: () => Navigator.of(
              context,
            ).pushNamed(AppRoutes.storePage, arguments: id),
          ),
      ],
    );
  }
}
