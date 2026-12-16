import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/constants/text_strings.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

/// "I agree to Privacy Policy and Terms of Use" with a checkbox; the two
/// links open the store's pages.
class TermsAndConditionsCheckbox extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const TermsAndConditionsCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  State<TermsAndConditionsCheckbox> createState() =>
      _TermsAndConditionsCheckboxState();
}

class _TermsAndConditionsCheckboxState
    extends State<TermsAndConditionsCheckbox> {
  late final _privacy = TapGestureRecognizer()..onTap = () => _open("privacy");
  late final _terms = TapGestureRecognizer()..onTap = () => _open("terms");

  void _open(String page) =>
      Navigator.of(context).pushNamed(AppRoutes.storePage, arguments: page);

  @override
  void dispose() {
    _privacy.dispose();
    _terms.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final onChanged = widget.onChanged;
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
                TextSpan(
                  text: YTexts.privacyPolicy,
                  style: linkStyle,
                  recognizer: _privacy,
                ),
                TextSpan(text: ' ${YTexts.and} ', style: textStyle),
                TextSpan(
                  text: YTexts.termsOfUse,
                  style: linkStyle,
                  recognizer: _terms,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
