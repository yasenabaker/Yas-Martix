import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/admin/features/customers/cubit/customer_details_cubit.dart';
import 'package:yas_martix/admin/features/customers/cubit/customers_cubit.dart';
import 'package:yas_martix/core/constants/enums.dart';
import 'package:yas_martix/core/data/repositories/admin/admin_repository.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_backend.dart';
import 'admin_screens_test.dart' show close, pumpAdmin, sampleOrders;

void main() {
  final sara = CustomerRecord(
    user: demoUser.copyWith(id: "c1", firstName: "Sara", lastName: "Ali"),
    registeredAt: DateTime(2026, 11, 1),
  );
  final omar = CustomerRecord(
    user: demoUser.copyWith(
      id: "c2",
      firstName: "Omar",
      lastName: "Hany",
      email: "omar@mail.com",
    ),
    registeredAt: DateTime(2026, 12, 1),
  );

  FakeAdminRepository admin() =>
      FakeAdminRepository(orders: sampleOrders(), customers: [sara, omar]);

  group("CustomersCubit", () {
    test("counts orders and money spent without cancelled orders", () async {
      final cubit = CustomersCubit(adminRepository: admin());
      await cubit.load();
      final orders = sampleOrders().where((o) => o.userId == "c1");
      expect(cubit.ordersOf(sara).length, orders.length);
      expect(
        cubit.spentBy(sara),
        closeTo(
          orders
              .where((o) => o.status != OrderStatus.cancelled)
              .fold<double>(0, (s, o) => s + o.total),
          0.001,
        ),
      );
      cubit.search("omar@");
      expect(cubit.state.visible.single.user.id, "c2");
      cubit.search("");
      cubit.sort(CustomersCubit.dateColumn, false);
      expect(cubit.state.visible.first.user.id, "c2");
    });
  });

  test("details load the customer's addresses", () async {
    final addresses = FakeAddressRepository();
    final cubit = CustomerDetailsCubit(
      addressRepository: addresses,
      customer: CustomerRecord(user: demoUser),
      orders: const [],
    );
    await cubit.load();
    expect(cubit.state.isLoading, isFalse);
    expect(cubit.state.addresses, isNotEmpty);
    expect(cubit.state.selectedAddressId, cubit.state.addresses.first.id);
  });

  testWidgets("open a customer from the table", (tester) async {
    await pumpAdmin(
      tester,
      deps: adminTestDependencies(
        auth: FakeAuthRepository(signedIn: true),
        admin: admin(),
      ),
    );
    await tester.tap(find.text("Customers").first);
    await settle(tester);
    expect(find.text("Sara Ali"), findsOneWidget);
    expect(find.byTooltip("Delete"), findsNothing);
    await tester.tap(find.byTooltip("View").first);
    await settle(tester);
    expect(find.text("Customer Information"), findsOneWidget);
    expect(find.text("Addresses"), findsOneWidget);
    expect(find.text("No saved addresses"), findsOneWidget);
    await close(tester);
  });
}
