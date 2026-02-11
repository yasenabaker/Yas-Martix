import 'package:flutter/material.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

import '../../../../core/common/widgets/image_text_widgets/vertical_image_text.dart';
import '../../../../core/constants/image_strings.dart';

class HomeCategories extends StatelessWidget {
  const HomeCategories({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: 6,
        scrollDirection: Axis.horizontal,
        itemBuilder: (_, index) {
          return VerticalImageText(
            image: YImageStrings.shoeIcon,
            onTap: () => YHelperFunctions.navigateToScreen(context, AppRoutes.subCategories),
            title: "Shoes",
          );
        },
      ),
    );
  }
}
