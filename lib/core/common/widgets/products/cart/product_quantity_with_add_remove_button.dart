import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/icons/circular_icon.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

class ProductQuantityWithAddRemoveButton extends StatelessWidget {
  /// Keys used by widget tests.
  static const removeButtonKey = ValueKey("quantity_remove_button");
  static const addButtonKey = ValueKey("quantity_add_button");

  final int quantity;
  final VoidCallback? onAdd, onRemove;

  const ProductQuantityWithAddRemoveButton({
    super.key,
    required this.quantity,
    this.onAdd,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularIcon(
          key: removeButtonKey,
          icon: quantity == 1 ? Iconsax.trash : Iconsax.minus,
          width: 32,
          height: 32,
          iconColor: isDarkMode ? YAppColors.white : YAppColors.black,
          size: YSizes.md,
          backgroundColor: isDarkMode
              ? YAppColors.darkerGrey
              : YAppColors.light,
          onPressed: onRemove,
        ),
        const SizedBox(width: YSizes.spaceBtwItems),
        // Room for two digits, so the buttons do not move from 9 to 10.
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 20),
          child: Text(
            quantity.toString(),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        const SizedBox(width: YSizes.spaceBtwItems),
        CircularIcon(
          key: addButtonKey,
          icon: Iconsax.add,
          width: 32,
          height: 32,
          iconColor: YAppColors.white,
          size: YSizes.md,
          backgroundColor: YAppColors.primary,
          onPressed: onAdd,
        ),
      ],
    );
  }
}
