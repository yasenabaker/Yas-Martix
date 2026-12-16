import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// The white rounded card every admin section sits in.
class AdminCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const AdminCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(YSizes.md),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? YAppColors.darkerGrey
            : YAppColors.white,
        borderRadius: BorderRadius.circular(YSizes.cardRadiusLg),
        boxShadow: [
          BoxShadow(
            color: YAppColors.darkGrey.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// A small round icon with a soft background, as in the card titles.
class AdminIconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;

  const AdminIconBadge({super.key, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(YSizes.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: YSizes.iconSm),
    );
  }
}

/// Card heading: icon + title.
class AdminCardTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const AdminCardTitle({
    super.key,
    required this.icon,
    required this.title,
    this.color = YAppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AdminIconBadge(icon: icon, color: color),
        const SizedBox(width: YSizes.spaceBtwItems / 2),
        Flexible(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
