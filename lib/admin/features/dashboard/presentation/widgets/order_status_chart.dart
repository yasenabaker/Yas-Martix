import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/admin/core/widgets/order_status_style.dart';
import 'package:yas_martix/admin/features/dashboard/dashboard_stats.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/extensions/price_extension.dart';

/// Donut of orders by status plus the Status / Orders / Total table
/// (course video 75).
class OrderStatusChart extends StatelessWidget {
  final Map<OrderStatus, StatusSummary> byStatus;

  const OrderStatusChart({super.key, required this.byStatus});

  @override
  Widget build(BuildContext context) {
    final statuses = OrderStatus.values.where(byStatus.containsKey).toList();
    final textTheme = Theme.of(context).textTheme;

    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AdminCardTitle(
            icon: Iconsax.status,
            title: "Orders Status",
            color: YAppColors.warning,
          ),
          const SizedBox(height: YSizes.spaceBtwSections),
          SizedBox(
            height: 260,
            child: statuses.isEmpty
                ? Center(
                    child: Text("No orders yet", style: textTheme.bodyMedium),
                  )
                : PieChart(
                    PieChartData(
                      centerSpaceRadius: 50,
                      sectionsSpace: 0,
                      sections: [
                        for (final status in statuses)
                          PieChartSectionData(
                            value: byStatus[status]!.count.toDouble(),
                            title: "${byStatus[status]!.count}",
                            color: status.color,
                            radius: 70,
                            titleStyle: const TextStyle(
                              color: YAppColors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: YSizes.spaceBtwItems),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(2),
              1: FlexColumnWidth(),
              2: FlexColumnWidth(1.5),
            },
            children: [
              TableRow(
                children: [
                  for (final heading in ["Status", "Orders", "Total"])
                    Padding(
                      padding: const EdgeInsets.only(bottom: YSizes.sm),
                      child: Text(heading, style: textTheme.labelLarge),
                    ),
                ],
              ),
              for (final status in statuses)
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: YSizes.sm),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 6,
                            backgroundColor: status.color,
                          ),
                          const SizedBox(width: YSizes.sm),
                          Flexible(child: Text(status.label)),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: YSizes.sm),
                      child: Text("${byStatus[status]!.count}"),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: YSizes.sm),
                      child: Text(byStatus[status]!.total.asPrice),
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
