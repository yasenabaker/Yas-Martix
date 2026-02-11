import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/containers/circular_container.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

class ProductChoiceChip extends StatelessWidget {
  final String text;
  final bool selected;
  final void Function(bool)? onSelected;

  const ProductChoiceChip({
    super.key,
    required this.text,
    required this.selected,
    this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasColor = YHelperFunctions.getColor(text) != null;
    final Color? color = YHelperFunctions.getColor(text);

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Theme(
        data: Theme.of(context).copyWith(canvasColor: Colors.transparent),
        child: ChoiceChip(
          label: hasColor ? const SizedBox() : Text(text),
          selected: selected,
          onSelected: onSelected,
          labelStyle: TextStyle(color: selected ? YAppColors.white : null),
          avatar: hasColor
              ? CircularContainer(
                  backgroundColor: color!,
                  width: 50,
                  height: 50,
                )
              : null,
          shape: hasColor ? CircleBorder() : null,
          labelPadding: hasColor ? EdgeInsets.all(0) : null,
          backgroundColor: hasColor ? color : null,
          padding: hasColor ? EdgeInsets.all(0) : null,
          //selectedColor: Colors.green,
        ),
      ),
    );
  }
}
