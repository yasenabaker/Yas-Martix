import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

import '../../containers/rounded_container.dart';

class CouponCode extends StatelessWidget {
  const CouponCode({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);
    
    return RoundedContainer(
      showBorder: true,
      backgroundColor: isDarkMode ? YAppColors.dark : YAppColors.white,
      padding: const EdgeInsets.only(
        bottom: YSizes.sm,
        top: YSizes.sm,
        right: YSizes.sm,
        left: YSizes.md,
      ),
      child: Row(
        children: [
          /// Text Field
          Flexible(
            child: TextFormField(
              decoration: InputDecoration(
                hintText: "Have a promo code ? Enter here",
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
              ),
            ),
          ),

          /// Apply Button
          SizedBox(
            width: 80,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                foregroundColor: isDarkMode
                    ? YAppColors.white.withAlpha(100)
                    : YAppColors.black.withAlpha(100),
                backgroundColor: Colors.grey.withAlpha(20),
                side: BorderSide(color: Colors.grey.withAlpha(10)),
              ),
              child: Text("Apply"),
            ),
          ),
        ],
      ),
    );
  }
}
