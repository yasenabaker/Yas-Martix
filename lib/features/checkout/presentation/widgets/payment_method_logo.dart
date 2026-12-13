import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/containers/rounded_container.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/extensions/payment_method_extension.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

class PaymentMethodLogo extends StatelessWidget {
  final PaymentMethod method;

  const PaymentMethodLogo({super.key, required this.method});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = YHelperFunctions.isDarkMode(context);

    return RoundedContainer(
      width: 60,
      height: 35,
      backgroundColor: isDarkMode ? YAppColors.light : YAppColors.white,
      padding: const EdgeInsets.all(YSizes.sm),
      child: Image(image: AssetImage(method.image), fit: BoxFit.contain),
    );
  }
}
