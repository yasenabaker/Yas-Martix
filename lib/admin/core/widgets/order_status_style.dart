import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// Colours and labels per order status, shared by charts and tables
/// (the course's colours: pending blue, processing orange, shipped
/// purple, delivered green).
extension OrderStatusStyle on OrderStatus {
  String get label => switch (this) {
    OrderStatus.pending => "Pending",
    OrderStatus.processing => "Processing",
    OrderStatus.shipped => "Shipped",
    OrderStatus.delivered => "Delivered",
    OrderStatus.cancelled => "Cancelled",
  };

  Color get color => switch (this) {
    OrderStatus.pending => const Color(0xFF2196F3),
    OrderStatus.processing => const Color(0xFFFF9800),
    OrderStatus.shipped => const Color(0xFF9C27B0),
    OrderStatus.delivered => const Color(0xFF4CAF50),
    OrderStatus.cancelled => const Color(0xFFE53935),
  };
}

/// The rounded coloured status label in order tables.
class OrderStatusChip extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: YSizes.sm + 4,
        vertical: YSizes.xs,
      ),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(YSizes.cardRadiusSm),
      ),
      child: Text(
        status.label,
        style: Theme.of(
          context,
        ).textTheme.labelMedium!.copyWith(color: status.color),
      ),
    );
  }
}
