import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/constants/text_strings.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

/// "I agree to Privacy Policy and Terms of Use" with a checkbox.
class TermsAndConditionsCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const TermsAndConditionsCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = YHelperFunctions.isDarkMode(context);
    final linkColor = isDark ? YAppColors.light : YAppColors.primary;
    final linkStyle = Theme.of(context).textTheme.bodyMedium!.copyWith(
      fontSize: 13,
      color: linkColor,
      decoration: TextDecoration.underline,
      decorationColor: linkColor,
    );
    final textStyle = Theme.of(
      context,
    ).textTheme.bodySmall!.copyWith(fontSize: 12);

    return Row(
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(
            value: value,
            onChanged: (checked) => onChanged(checked ?? false),
          ),
        ),
        const SizedBox(width: YSizes.spaceBtwItems),
        Flexible(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${YTexts.iAgreeTo} ', style: textStyle),
                TextSpan(text: YTexts.privacyPolicy, style: linkStyle),
                TextSpan(text: ' ${YTexts.and} ', style: textStyle),
                TextSpan(text: YTexts.termsOfUse, style: linkStyle),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
