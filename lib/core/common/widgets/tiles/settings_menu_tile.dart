import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/app_colors.dart';

class SettingsMenuTile extends StatelessWidget {
  final String title;
  final String subTitle;
  final IconData icon;
  final Widget? trailing;
  final VoidCallback? onTap;

  const SettingsMenuTile({
    super.key,
    required this.title,
    required this.subTitle,
    required this.icon,
    this.onTap, 
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 28, color: YAppColors.primary,),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium,),
      subtitle: Text(subTitle, style: Theme.of(context).textTheme.labelMedium,),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
