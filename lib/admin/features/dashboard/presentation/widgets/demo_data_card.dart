import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// Loads test data (customers, orders, promo codes, banners and, if the
/// store is empty, the sample catalogue) or removes it again.
class DemoDataCard extends StatelessWidget {
  final int demoCustomers;
  final bool hasProducts;
  final bool isBusy;
  final VoidCallback onLoad;
  final VoidCallback onRemove;

  const DemoDataCard({
    super.key,
    required this.demoCustomers,
    required this.hasProducts,
    required this.isBusy,
    required this.onLoad,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final loaded = demoCustomers > 0;
    return AdminCard(
      child: Wrap(
        spacing: YSizes.spaceBtwItems,
        runSpacing: YSizes.spaceBtwItems,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AdminCardTitle(
                  icon: Iconsax.magicpen,
                  title: loaded
                      ? "Demo data is loaded ($demoCustomers customers)"
                      : hasProducts
                      ? "Try the panel with demo data"
                      : "Your store has no products yet",
                  color: loaded ? YAppColors.success : YAppColors.warning,
                ),
                const SizedBox(height: YSizes.sm),
                Text(
                  loaded
                      ? "Demo customers and their orders are marked as demo. "
                            "Remove them before the store goes live; your "
                            "products, codes and banners stay."
                      : "Adds 12 customers with addresses, 36 orders over the "
                            "last six months, the codes YAS10, WELCOME20 and "
                            "EID50, and home banners"
                            "${hasProducts ? "" : ", after importing the sample catalogue"}.",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          SizedBox(
            width: 240,
            child: loaded
                ? OutlinedButton.icon(
                    onPressed: isBusy ? null : onRemove,
                    icon: const Icon(Iconsax.trash),
                    label: const Text("Remove demo data"),
                  )
                : AppButton(
                    text: "Load demo data",
                    isLoading: isBusy,
                    onPressed: onLoad,
                  ),
          ),
        ],
      ),
    );
  }
}
