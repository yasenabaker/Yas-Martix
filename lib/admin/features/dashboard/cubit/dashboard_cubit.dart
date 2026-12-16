import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yas_martix/admin/features/dashboard/dashboard_stats.dart';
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

  const DashboardLoaded(
    this.stats, {
    required this.productCount,
    this.isImporting = false,
  });
}

class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);
}

class DashboardCubit extends Cubit<DashboardState> {
  final AdminRepository _admin;

  /// The bundled sample, used by "Import sample catalogue".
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
