import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// Stands in for a section that is still being built, so every menu item
/// already opens a real page with the same layout.
class SectionInProgressScreen extends StatelessWidget {
  final String route;

  const SectionInProgressScreen({super.key, required this.route});

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      route: route,
      child: AdminCard(
        padding: const EdgeInsets.all(YSizes.xl),
        child: Column(
          children: [
            const Icon(Iconsax.code, size: 48),
            const SizedBox(height: YSizes.spaceBtwItems),
            Text(
              "This section is being built",
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
