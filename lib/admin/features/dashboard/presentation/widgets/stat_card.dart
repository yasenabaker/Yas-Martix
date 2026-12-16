import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/features/dashboard/dashboard_stats.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// "Sales total  $30,117.28   ↑25% Compared to last month".
class StatCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final StatValue stat;

  /// Turns the number into text (money for sales, a count for orders).
  final String Function(double value) format;

  const StatCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.stat,
    required this.format,
  });

  @override
  Widget build(BuildContext context) {
    final change = stat.changePercent;
    final up = (change ?? 0) >= 0;
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminCardTitle(icon: icon, title: title, color: color),
          const SizedBox(height: YSizes.spaceBtwSections),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    format(stat.value),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              const SizedBox(width: YSizes.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (change == null)
                    Text("—", style: Theme.of(context).textTheme.labelMedium)
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          up ? Iconsax.arrow_up_3 : Iconsax.arrow_down,
                          size: YSizes.iconSm,
                          color: up ? YAppColors.success : YAppColors.error,
                        ),
                        Text(
                          "${change.abs().toStringAsFixed(0)}%",
                          style: Theme.of(context).textTheme.labelMedium!
                              .copyWith(
                                color: up
                                    ? YAppColors.success
                                    : YAppColors.error,
                              ),
                        ),
                      ],
                    ),
                  Text(
                    "Compared to last month",
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
