import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/models/order_model.dart';

/// A dashboard number with its change against last month.
class StatValue {
  final double value;

  /// Percent change this month vs last month; null when last month had
  /// nothing to compare with (the course shows fixed fake percentages).
  final double? changePercent;

  const StatValue(this.value, this.changePercent);
}

class StatusSummary {
  final int count;
  final double total;

  const StatusSummary(this.count, this.total);
}

/// Everything the dashboard shows, calculated from real orders.
class DashboardStats {
  final StatValue salesTotal;
  final StatValue averageOrderValue;
  final StatValue totalOrders;
  final StatValue customers;

  /// Sales of the current week, Monday first (7 values).
  final List<double> weeklySales;
  final Map<OrderStatus, StatusSummary> byStatus;
  final List<OrderModel> recentOrders;

  const DashboardStats({
    required this.salesTotal,
    required this.averageOrderValue,
    required this.totalOrders,
    required this.customers,
    required this.weeklySales,
    required this.byStatus,
    required this.recentOrders,
  });

  /// Cancelled orders are not sales. An empty store gives zeros, never
  /// NaN (the course shows "$NaN" for the average while loading).
  factory DashboardStats.from({
    required List<OrderModel> orders,
    required List<DateTime?> customerRegistrations,
    required DateTime now,
  }) {
    final sales = orders.where((o) => o.status != OrderStatus.cancelled);
    final thisMonth = DateTime(now.year, now.month);
    final lastMonth = DateTime(now.year, now.month - 1);

    bool inMonth(DateTime date, DateTime month) =>
        date.year == month.year && date.month == month.month;
    Iterable<OrderModel> salesIn(DateTime month) =>
        sales.where((o) => inMonth(o.orderDate, month));
    double sum(Iterable<OrderModel> list) =>
        list.fold(0, (total, order) => total + order.total);
    double average(Iterable<OrderModel> list) =>
        list.isEmpty ? 0 : sum(list) / list.length;
    double? change(double current, double previous) =>
        previous == 0 ? null : (current - previous) / previous * 100;

    final current = salesIn(thisMonth);
    final previous = salesIn(lastMonth);
    final newCustomers = customerRegistrations
        .where((d) => d != null && inMonth(d, thisMonth))
        .length;
    final lastMonthCustomers = customerRegistrations
        .where((d) => d != null && inMonth(d, lastMonth))
        .length;

    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    final weekly = List<double>.filled(7, 0);
    for (final order in sales) {
      final day = DateTime(
        order.orderDate.year,
        order.orderDate.month,
        order.orderDate.day,
      );
      final index = day.difference(monday).inDays;
      if (index >= 0 && index < 7) weekly[index] += order.total;
    }

    final byStatus = <OrderStatus, StatusSummary>{};
    for (final order in orders) {
      final old = byStatus[order.status] ?? const StatusSummary(0, 0);
      byStatus[order.status] = StatusSummary(
        old.count + 1,
        old.total + order.total,
      );
    }

    final recent = [...orders]
      ..sort((a, b) => b.orderDate.compareTo(a.orderDate));

    return DashboardStats(
      salesTotal: StatValue(sum(sales), change(sum(current), sum(previous))),
      averageOrderValue: StatValue(
        average(sales),
        change(average(current), average(previous)),
      ),
      totalOrders: StatValue(
        sales.length.toDouble(),
        change(current.length.toDouble(), previous.length.toDouble()),
      ),
      customers: StatValue(
        customerRegistrations.length.toDouble(),
        change(newCustomers.toDouble(), lastMonthCustomers.toDouble()),
      ),
      weeklySales: weekly,
      byStatus: byStatus,
      recentOrders: recent,
    );
  }
}
