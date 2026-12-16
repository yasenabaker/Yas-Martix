import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/admin/features/dashboard/dashboard_stats.dart';
import 'package:yas_martix/core/data/demo/demo_data.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';
import 'package:yas_martix/core/data/repositories/shop_repository.dart';
import 'package:yas_martix/core/utils/exceptions/app_exception.dart';

sealed class DashboardState {
  const DashboardState();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  final DashboardStats stats;

  /// Products in Firestore; 0 means the catalogue was not imported yet.
  final int productCount;
  final bool isImporting;

  /// Demo customers in the store (0: no demo data loaded).
  final int demoCustomers;

  const DashboardLoaded(
    this.stats, {
    required this.productCount,
    this.isImporting = false,
    this.demoCustomers = 0,
  });
}

class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);
}

class DashboardCubit extends Cubit<DashboardState> {
  final AdminRepository _admin;

  /// The bundled sample, used by "Load demo data".
  final ShopRepository _sample;
  final DateTime Function() _now;

  DashboardCubit({
    required AdminRepository adminRepository,
    required ShopRepository sampleCatalog,
    DateTime Function()? clock,
  }) : _admin = adminRepository,
       _sample = sampleCatalog,
       _now = clock ?? DateTime.now,
       super(const DashboardLoading());

  Future<void> load() async {
    emit(const DashboardLoading());
    try {
      final (orders, customers, productCount) = await (
        _admin.fetchAllOrders(),
        _admin.fetchCustomers(),
        _admin.countProducts(),
      ).wait;
      emit(
        DashboardLoaded(
          DashboardStats.from(
            orders: orders,
            customerRegistrations: [for (final c in customers) c.registeredAt],
            now: _now(),
          ),
          productCount: productCount,
          demoCustomers: customers
              .where((c) => DemoData.isDemoId(c.user.id))
              .length,
        ),
      );
    } catch (error) {
      final cause = error is ParallelWaitError ? error.errors : error;
      emit(DashboardError(AppException.from(_firstError(cause)).message));
    }
  }

  static Object _firstError(Object cause) {
    if (cause is (Object?, Object?, Object?)) {
      return cause.$1 ?? cause.$2 ?? cause.$3 ?? cause;
    }
    return cause;
  }

  /// Fills the store with test data: the sample catalogue if there are no
  /// products yet, then demo customers, orders, promo codes and banners.
  Future<String?> loadDemoData() => _busy(() async {
    final current = state as DashboardLoaded;
    final sample = await _sample.fetchCatalog();
    if (current.productCount == 0) await _admin.importCatalog(sample);
    await _admin.loadDemoData(DemoData.build(sample, now: _now()));
  });

  /// Removes the demo customers and orders (the catalogue stays).
  Future<String?> removeDemoData() => _busy(_admin.removeDemoData);

  Future<String?> _busy(Future<void> Function() work) async {
    final current = state;
    if (current is! DashboardLoaded) return null;
    emit(
      DashboardLoaded(
        current.stats,
        productCount: current.productCount,
        demoCustomers: current.demoCustomers,
        isImporting: true,
      ),
    );
    try {
      await work();
      await load();
      return null;
    } catch (error) {
      emit(
        DashboardLoaded(
          current.stats,
          productCount: current.productCount,
          demoCustomers: current.demoCustomers,
        ),
      );
      return AppException.from(error).message;
    }
  }

  /// Copies the sample catalogue into Firestore, then reloads.
  Future<String?> importSampleCatalog() async {
    final current = state;
    if (current is! DashboardLoaded) return null;
    emit(
      DashboardLoaded(
        current.stats,
        productCount: current.productCount,
        isImporting: true,
      ),
    );
    try {
      await _admin.importCatalog(await _sample.fetchCatalog());
      await load();
      return null;
    } catch (error) {
      emit(DashboardLoaded(current.stats, productCount: current.productCount));
      return AppException.from(error).message;
    }
  }
}
