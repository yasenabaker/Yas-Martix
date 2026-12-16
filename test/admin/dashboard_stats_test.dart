import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/admin/features/dashboard/dashboard_stats.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/order_model.dart';

import '../helpers/fake_backend.dart';

OrderModel _order(
  DateTime date,
  double subtotal, {
  OrderStatus status = OrderStatus.pending,
}) => OrderModel(
  id: "id${date.microsecondsSinceEpoch}$subtotal",
  items: const [],
  address: demoAddresses.first,
  paymentMethod: PaymentMethod.visa,
  subtotal: subtotal,
  shippingFee: 0,
  taxFee: 0,
  status: status,
  orderDate: date,
);

void main() {
  // Wednesday 16 Dec 2026.
  final now = DateTime(2026, 12, 16, 10);

  test("an empty store shows zeros, never NaN", () {
    final stats = DashboardStats.from(
      orders: const [],
      customerRegistrations: const [],
      now: now,
    );

    expect(stats.salesTotal.value, 0);
    expect(stats.averageOrderValue.value, 0);
    expect(stats.averageOrderValue.value.isNaN, isFalse);
    expect(
      stats.totalOrders.changePercent,
      isNull,
      reason: "nothing to compare",
    );
    expect(stats.weeklySales, List.filled(7, 0.0));
  });

  test("cancelled orders are not sales but still count per status", () {
    final stats = DashboardStats.from(
      orders: [
        _order(now, 100),
        _order(now, 300, status: OrderStatus.cancelled),
      ],
      customerRegistrations: const [],
      now: now,
    );

    expect(stats.salesTotal.value, 100);
    expect(stats.totalOrders.value, 1);
    expect(stats.byStatus[OrderStatus.cancelled]!.count, 1);
    expect(stats.byStatus[OrderStatus.cancelled]!.total, 300);
  });

  test("changes compare this month with last month (real, not fixed)", () {
    final stats = DashboardStats.from(
      orders: [
        _order(DateTime(2026, 11, 5), 100),
        _order(DateTime(2026, 11, 20), 100),
        _order(DateTime(2026, 12, 2), 250),
      ],
      customerRegistrations: [
        DateTime(2026, 11, 1),
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 3),
        null,
      ],
      now: now,
    );

    expect(stats.salesTotal.changePercent, 25); // 250 vs 200
    expect(stats.totalOrders.changePercent, -50); // 1 vs 2
    expect(stats.averageOrderValue.changePercent, 150); // 250 vs 100
    expect(stats.customers.value, 4);
    expect(stats.customers.changePercent, 100); // 2 new vs 1
  });

  test("January compares with December of the year before", () {
    final stats = DashboardStats.from(
      orders: [
        _order(DateTime(2025, 12, 10), 100),
        _order(DateTime(2026, 1, 3), 50),
      ],
      customerRegistrations: const [],
      now: DateTime(2026, 1, 15),
    );
    expect(stats.salesTotal.changePercent, -50);
  });

  test("weekly sales: Monday to Sunday of this week only", () {
    final stats = DashboardStats.from(
      orders: [
        _order(DateTime(2026, 12, 14, 9), 40), // Monday
        _order(DateTime(2026, 12, 14, 18), 60), // Monday
        _order(DateTime(2026, 12, 16), 30), // Wednesday
        _order(DateTime(2026, 12, 13), 999), // last Sunday
      ],
      customerRegistrations: const [],
      now: now,
    );

    expect(stats.weeklySales, [100, 0, 30, 0, 0, 0, 0]);
  });

  test("recent orders are newest first", () {
    final stats = DashboardStats.from(
      orders: [
        _order(DateTime(2026, 12, 1), 1),
        _order(DateTime(2026, 12, 10), 2),
      ],
      customerRegistrations: const [],
      now: now,
    );
    expect(stats.recentOrders.first.subtotal, 2);
  });
}
