import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/app_colors.dart';

/// A tickable chip (categories of a brand or product). When ticked it is
/// filled with the brand colour, so its label turns white like the check
/// mark (ISSUES_LOG UI-01). FilterChip doesn't take the theme's selected
/// label style, so it is set here, once.
class AppFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(label),
    selected: selected,
    onSelected: onSelected,
    labelStyle: selected ? const TextStyle(color: YAppColors.white) : null,
  );
}
