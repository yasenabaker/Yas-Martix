import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/admin/features/coupons/cubit/coupon_form_cubit.dart';
import 'package:yas_martix/admin/features/coupons/cubit/coupons_cubit.dart';
import 'package:yas_martix/core/data/models/coupon_model.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_backend.dart';
import 'admin_screens_test.dart' show close, pumpAdmin, sampleOrders;

const _eid = CouponModel(code: "EID25", type: CouponType.percent, value: 25);

void main() {
  test("discount: percent or fixed, never above the subtotal", () {
    final now = DateTime(2026, 12, 16);
    expect(_eid.discountFor(200, now), 50);
    const fixed = CouponModel(code: "OFF50", type: CouponType.fixed, value: 50);
    expect(fixed.discountFor(30, now), 30);
    expect(fixed.label, r"$50 off");
    final old = CouponModel(
      code: "OLD",
      type: CouponType.percent,
      value: 10,
      expiresAt: DateTime(2026, 1, 1),
    );
    expect(old.discountFor(100, now), 0);
  });

  test("the table counts how many orders used each code", () async {
    final orders = sampleOrders();
    final admin = FakeAdminRepository(
      orders: [
        for (final (i, o) in orders.indexed)
          i < 3 ? o.copyWith(couponCode: "EID25") : o,
      ],
    );
    final cubit = CouponsCubit(
      repository: fakeCoupons([_eid]),
      adminRepository: admin,
    );
    await cubit.load();
    expect(cubit.uses["EID25"], 3);
  });

  test("the form checks the code and the value", () async {
    final repo = fakeCoupons([_eid]);
    final cubit = CouponFormCubit(repository: repo, existing: [_eid]);
    expect(cubit.validateCode("ab"), isNotNull);
    expect(cubit.validateCode("eid25"), contains("exists"));
    expect(cubit.validateCode("new-year_26"), isNull);
    expect(CouponFormCubit.validateValue("95", CouponType.percent), isNotNull);
    expect(CouponFormCubit.validateValue("95", CouponType.fixed), isNull);
    await cubit.save(
      code: " ramadan ",
      type: CouponType.fixed,
      value: "20",
      minimumOrder: "100",
      active: true,
      expiresAt: DateTime(2027, 3, 30),
    );
    final saved = repo.items.last;
    expect(saved.code, "RAMADAN");
    expect(saved.minimumOrder, 100);
    expect(saved.expiresAt, DateTime(2027, 3, 30, 23, 59, 59));
  });

  testWidgets("create a coupon from the panel", (tester) async {
    final repo = fakeCoupons();
    await pumpAdmin(
      tester,
      deps: adminTestDependencies(
        auth: FakeAuthRepository(signedIn: true),
        coupons: repo,
      ),
    );
    await tester.tap(find.text("Coupons").first);
    await settle(tester);
    await tester.tap(find.text("Create New Coupon"));
    await settle(tester);
    await tester.enterText(find.widgetWithText(TextFormField, "Code"), "eid25");
    await tester.enterText(
      find.widgetWithText(TextFormField, "Discount (%)"),
      "25",
    );
    await tester.tap(find.text("Create"));
    await settle(tester);
    expect(repo.items.single.code, "EID25");
    expect(find.text("Coupon created"), findsOneWidget);
    expect(find.text("25% off"), findsOneWidget);
    await close(tester);
  });
}
