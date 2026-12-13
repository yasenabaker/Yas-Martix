import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/data/models/address_model.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

class AddressCard extends StatelessWidget {
  final AddressModel address;
  final bool isSelected;
  final VoidCallback? onTap, onDelete;

  const AddressCard({
    super.key,
    required this.address,
    required this.isSelected,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: YSizes.spaceBtwSections),
      child: GestureDetector(
        onTap: onTap,
        child: RoundedContainer(
          width: double.infinity,
          showBorder: true,
          borderColor: isSelected
              ? YAppColors.primary
              : (isDarkMode ? YAppColors.darkerGrey : YAppColors.grey),
          backgroundColor: isSelected
              ? YAppColors.primary.withAlpha(60)
              : Colors.transparent,
          padding: const EdgeInsets.all(YSizes.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      address.name,
                      style: Theme.of(context).textTheme.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: YSizes.sm / 2),
                    Text(
                      address.phoneNumber,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: YSizes.sm / 2),
                    Text(address.fullAddress, softWrap: true),
                  ],
                ),
              ),
              Column(
                children: [
                  if (isSelected)
                    Icon(
                      Iconsax.tick_circle5,
                      color: isDarkMode ? YAppColors.white : YAppColors.primary,
                    ),
                  if (onDelete != null)
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(Iconsax.trash, size: 20),
                      tooltip: "Delete address",
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
