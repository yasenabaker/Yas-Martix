import 'package:flutter/material.dart';
import 'package:readmore/readmore.dart';
import 'package:yas_martix/core/constants/app_colors.dart';

/// Long text that is cut after [trimLength] characters with a
/// "Read More / Read Less" link. Used for descriptions, reviews and store replies.
class ExpandableText extends StatelessWidget {
  final String text;
  final int trimLength;
  final String moreText, lessText;

  const ExpandableText(
    this.text, {
    super.key,
    this.trimLength = 100,
    this.moreText = " Read More",
    this.lessText = " Read Less",
  });

  static const _linkStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: YAppColors.primary,
  );

  @override
  Widget build(BuildContext context) {
    return ReadMoreText(
      text,
      trimLength: trimLength,
      trimMode: TrimMode.Length,
      trimCollapsedText: moreText,
      trimExpandedText: lessText,
      textAlign: TextAlign.start,
      moreStyle: _linkStyle,
      lessStyle: _linkStyle,
    );
  }
}
