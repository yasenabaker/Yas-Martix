import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/admin/core/layout/admin_breakpoints.dart';
import 'package:yas_martix/admin/core/layout/admin_layout.dart';
import 'package:yas_martix/admin/core/navigation/admin_routes.dart';
import 'package:yas_martix/admin/core/widgets/admin_loader.dart';
import 'package:yas_martix/admin/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:yas_martix/admin/features/dashboard/presentation/widgets/demo_data_card.dart';
import 'package:yas_martix/admin/features/dashboard/presentation/widgets/order_status_chart.dart';
import 'package:yas_martix/admin/features/dashboard/presentation/widgets/recent_orders_table.dart';
import 'package:yas_martix/admin/features/dashboard/presentation/widgets/stat_card.dart';
import 'package:yas_martix/admin/features/dashboard/presentation/widgets/weekly_sales_chart.dart';
import 'package:yas_martix/core/common/widgets/buttons/app_button.dart';
import 'package:yas_martix/core/common/widgets/loaders/app_loaders.dart';
import 'package:yas_martix/core/constants/app_colors.dart';
import 'package:yas_martix/core/constants/sizes.dart';
import 'package:yas_martix/core/extensions/price_extension.dart';

/// Sales, orders and customers at a glance (course video 106), all
/// calculated from real Firestore data.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      route: AdminRoutes.dashboard,
      showBreadcrumbs: false,
      child: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) => switch (state) {
          DashboardLoading() => const SizedBox(
            height: 400,
            child: AdminLoader(),
          ),
          DashboardError(:final message) => _ErrorView(message: message),
          DashboardLoaded() => _DashboardBody(state: state),
        },
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: YSizes.spaceBtwItems),
          SizedBox(
            width: 200,
            child: AppButton(
              text: "Try again",
              onPressed: context.read<DashboardCubit>().load,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  final DashboardLoaded state;

  const _DashboardBody({required this.state});

  Future<void> _run(
    BuildContext context,
    Future<String?> Function() work,
    String done,
  ) async {
    final error = await work();
    if (!context.mounted) return;
    if (error == null) {
      YLoaders.success(context, done);
    } else {
      YLoaders.error(context, "Something went wrong", message: error);
    }
  }

  Widget _demoCard(BuildContext context) {
    final cubit = context.read<DashboardCubit>();
    return DemoDataCard(
      demoCustomers: state.demoCustomers,
      hasProducts: state.productCount > 0,
      isBusy: state.isImporting,
      onLoad: () => _run(context, cubit.loadDemoData, "Demo data loaded"),
      onRemove: () => _run(context, cubit.removeDemoData, "Demo data removed"),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stats = state.stats;
    final desktop = AdminBreakpoints.isDesktop(context);
    final mobile = AdminBreakpoints.isMobile(context);
    const gap = SizedBox(
      width: YSizes.spaceBtwItems,
      height: YSizes.spaceBtwItems,
    );

    final cards = [
      StatCard(
        title: "Sales total",
        icon: Iconsax.note,
        color: YAppColors.primary,
        stat: stats.salesTotal,
        format: (v) => v.asPrice,
      ),
      StatCard(
        title: "Average Order Value",
        icon: Iconsax.external_drive,
        color: YAppColors.success,
        stat: stats.averageOrderValue,
        format: (v) => v.asPrice,
      ),
      // A count, not money (the course shows "$46" here).
      StatCard(
        title: "Total Orders",
        icon: Iconsax.box,
        color: const Color(0xFF9C27B0),
        stat: stats.totalOrders,
        format: (v) => v.toStringAsFixed(0),
      ),
      // The course labels this "Visitors" but counts customers.
      StatCard(
        title: "Customers",
        icon: Iconsax.user,
        color: YAppColors.error,
        stat: stats.customers,
        format: (v) => v.toStringAsFixed(0),
      ),
    ];

    final statGrid = mobile
        ? Column(
            children: [
              for (final card in cards) ...[card, gap],
            ],
          )
        : desktop
        ? Row(
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                Expanded(child: cards[i]),
                if (i < cards.length - 1) gap,
              ],
            ],
          )
        : Column(
            children: [
              Row(
                children: [
                  Expanded(child: cards[0]),
                  gap,
                  Expanded(child: cards[1]),
                ],
              ),
              gap,
              Row(
                children: [
                  Expanded(child: cards[2]),
                  gap,
                  Expanded(child: cards[3]),
                ],
              ),
            ],
          );

    final weekly = WeeklySalesChart(sales: stats.weeklySales);
    final recent = RecentOrdersTable(orders: stats.recentOrders);
    final statuses = OrderStatusChart(byStatus: stats.byStatus);

    return Column(
      children: [
        if (state.productCount == 0 || state.demoCustomers == 0) ...[
          _demoCard(context),
          gap,
        ],
        statGrid,
        if (!mobile) gap,
        if (desktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: Column(children: [weekly, gap, recent])),
              gap,
              Expanded(child: statuses),
            ],
          )
        else
          Column(children: [weekly, gap, statuses, gap, recent]),
        // Once loaded, the card moves to the bottom (to remove it later).
        if (state.productCount > 0 && state.demoCustomers > 0) ...[
          gap,
          _demoCard(context),
        ],
      ],
    );
  }
}
