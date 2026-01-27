import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/images/circular_image.dart';
import 'package:yas_martix/core/constants/image_strings.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

import '../../../constants/app_colors.dart';

class UserProfileTile extends StatelessWidget {
  const UserProfileTile({super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const CircularImage(
        imageURL: YImageStrings.user,
        width: 50,
        height: 50,
      ),
      title: Text(
        "Yassin Abaker",
        style: Theme.of(
          context,
        ).textTheme.headlineSmall!.apply(color: YAppColors.white),
      ),
      subtitle: Text(
        "support@gmail.com",
        style: Theme.of(
          context,
        ).textTheme.bodyMedium!.apply(color: YAppColors.white),
      ),
      trailing: IconButton(
        onPressed: () =>
            YHelperFunctions.navigateToScreen(context, AppRoutes.userProfile),
        icon: Icon(Iconsax.edit, color: YAppColors.white),
      ),
    );
  }
}
