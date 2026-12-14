import 'package:flutter/material.dart';

class SectionHeading extends StatelessWidget {
  final Color? textColor;
  final String title, buttonTitle;
  final VoidCallback? onPressed;
  final bool showSectionButton;

  const SectionHeading({
    super.key,
    this.textColor,
    required this.title,
    this.buttonTitle = "View All",
    this.onPressed,
    this.showSectionButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // The title gives way (ellipsis) so "View All" always stays visible.
        Flexible(
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall!.copyWith(color: textColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (showSectionButton)
          TextButton(onPressed: onPressed, child: Text(buttonTitle)),
      ],
    );
  }
}
