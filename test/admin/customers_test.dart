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
      productRepository: fakeProducts(),
      couponRepository: fakeCoupons(),
      settingsRepository: FakeSettingsRepository(),
      customer: CustomerRecord(user: demoUser),
      orders: const [],
    );
    await cubit.load();
    expect(cubit.state.isLoading, isFalse);
    expect(cubit.state.addresses, isNotEmpty);
    expect(cubit.state.selectedAddressId, cubit.state.addresses.first.id);
  });

  test("totals skip cancelled orders; the last order is the newest", () {
    final orders = sampleOrders();
    final cubit = CustomerDetailsCubit(
      addressRepository: FakeAddressRepository(),
      productRepository: fakeProducts(),
      couponRepository: fakeCoupons(),
      settingsRepository: FakeSettingsRepository(),
      customer: sara,
      orders: orders,
    );
    final live = orders.where((o) => o.status != OrderStatus.cancelled);
    final spent = live.fold<double>(0, (s, o) => s + o.total);
    expect(cubit.totalSpent, closeTo(spent, 0.001));
    expect(cubit.averageOrderValue, closeTo(spent / live.length, 0.001));
    expect(
      cubit.lastOrder!.orderDate,
      orders.map((o) => o.orderDate).reduce((a, b) => a.isAfter(b) ? a : b),
    );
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
    // Contact details stay masked in the table.
    expect(find.text("omar@mail.com"), findsNothing);
    expect(find.text("om••••@•••.com"), findsOneWidget);
    expect(find.text(demoUser.phoneNumber), findsNothing);
    await tester.tap(find.byTooltip("View").first);
    await settle(tester);
    expect(find.text("Customer Information"), findsOneWidget);
    expect(find.text("Shipping Address"), findsOneWidget);
    expect(find.text("No saved addresses"), findsOneWidget);
    expect(find.textContaining("Total Spent"), findsOneWidget);
    // The phone shows only when the admin asks for it.
    expect(find.text(demoUser.phoneNumber), findsNothing);
    final eye = find.byTooltip("Show");
    expect(eye, findsWidgets);
    await tester.ensureVisible(eye.last);
    await tester.tap(eye.last);
    await tester.pump();
    expect(find.text(demoUser.phoneNumber), findsOneWidget);
    // An order opens its details page, as in the course.
    final first = find.bySemanticsLabel(RegExp("^Open order"));
    expect(first, findsWidgets);
    await tester.ensureVisible(first.first);
    await tester.tap(first.first);
    await settle(tester);
    expect(find.text("Order Information"), findsOneWidget);
    await close(tester);
  });
}
