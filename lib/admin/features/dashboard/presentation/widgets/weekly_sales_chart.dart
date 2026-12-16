import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/widgets/admin_card.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// Bar chart of this week's sales, Monday to Sunday (course video 74).
class WeeklySalesChart extends StatelessWidget {
  final List<double> sales;

  const WeeklySalesChart({super.key, required this.sales});

  static const days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

  @override
  Widget build(BuildContext context) {
    final highest = sales.fold<double>(0, math.max);
    // A round top so the axis reads 0, 25%, 50%... of a clean number.
    final top = highest <= 0 ? 100.0 : (highest * 1.1 / 10).ceil() * 10.0;
    final labelStyle = Theme.of(context).textTheme.labelSmall;

    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AdminCardTitle(icon: Iconsax.graph, title: "Weekly Sales"),
          const SizedBox(height: YSizes.spaceBtwSections),
          SizedBox(
            height: 300,
            child: BarChart(
              BarChartData(
                maxY: top,
                minY: 0,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, _, rod, _) => BarTooltipItem(
                      "\$${rod.toY.toStringAsFixed(2)}",
                      const TextStyle(color: YAppColors.white),
                    ),
                  ),
                ),
                gridData: FlGridData(
                  drawVerticalLine: true,
                  horizontalInterval: top / 8,
                  getDrawingHorizontalLine: (_) => const FlLine(
                    color: YAppColors.grey,
                    dashArray: [8, 4],
                    strokeWidth: 1,
                  ),
                  getDrawingVerticalLine: (_) => const FlLine(
                    color: YAppColors.grey,
                    dashArray: [8, 4],
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) => Padding(
                        padding: const EdgeInsets.only(top: YSizes.xs),
                        child: Text(days[value.toInt()], style: labelStyle),
                      ),
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 44,
                      interval: top / 8,
                      getTitlesWidget: (value, _) =>
                          Text(_short(value), style: labelStyle),
                    ),
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < 7; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: sales[i],
                          width: 24,
                          color: YAppColors.primary,
                          borderRadius: BorderRadius.circular(YSizes.sm),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 3800 -> "3.8K".
  static String _short(double value) => value >= 1000
      ? "${(value / 1000).toStringAsFixed(value % 1000 == 0 ? 0 : 1)}K"
      : value.toStringAsFixed(0);
}
