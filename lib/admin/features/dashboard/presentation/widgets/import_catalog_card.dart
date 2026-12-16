import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// Shown while Firestore has no products: copies the bundled sample
/// catalogue in, so the store starts with real data to manage.
class ImportCatalogCard extends StatelessWidget {
  final bool isImporting;
  final VoidCallback onImport;

  const ImportCatalogCard({
    super.key,
    required this.isImporting,
    required this.onImport,
  });

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Wrap(
        spacing: YSizes.spaceBtwItems,
        runSpacing: YSizes.spaceBtwItems,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AdminCardTitle(
                  icon: Iconsax.document_upload,
                  title: "Your store has no products yet",
                  color: YAppColors.warning,
                ),
                const SizedBox(height: YSizes.sm),
                Text(
                  "Import the sample catalogue (categories, brands and "
                  "products) to Firestore. You can edit or delete everything "
                  "afterwards.",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          SizedBox(
            width: 260,
            child: AppButton(
              text: "Import sample catalogue",
              isLoading: isImporting,
              onPressed: onImport,
            ),
          ),
        ],
      ),
    );
  }
}
