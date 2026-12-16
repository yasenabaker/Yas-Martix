import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/admin/features/settings/cubit/settings_cubit.dart';
import 'package:yas_martix/core/data/models/store_settings.dart';
import 'package:yas_martix/features/checkout/cubits/checkout_cubit/checkout_cubit.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_backend.dart';
import 'admin_screens_test.dart' show close, pumpAdmin;

void main() {
  test("store settings: tax, shipping and free shipping", () {
    const s = StoreSettings(
      taxRate: 14,
      shippingFee: 50,
      freeShippingOver: 1000,
    );
    expect(s.taxFor(200), 28);
    expect(s.shippingFor(200), 50);
    expect(s.shippingFor(1000), 0);
    expect(s.shippingFor(0), 0);
    final summary = CheckoutCubit(
      couponRepository: FakeCouponRepository(),
    ).state.summary(200, s);
    expect(summary.total, 278);
  });

  test("settings are checked before saving", () async {
    final repo = FakeSettingsRepository();
    final cubit = SettingsCubit(repository: repo);
    await cubit.load();
    await cubit.save(
      storeName: "Yas",
      taxRate: "45",
      shippingFee: "5",
      freeShippingOver: "0",
    );
    expect(cubit.state.errorMessage, contains("0 to 30"));
    await cubit.save(
      storeName: "Yas Martix",
      taxRate: "14",
      shippingFee: "50",
      freeShippingOver: "1500",
    );
    expect(repo.settings.taxRate, 14);
    expect(cubit.state.saved, isTrue);
  });

  testWidgets("profile: change the name; the header shows it", (tester) async {
    await pumpAdmin(
      tester,
      deps: adminTestDependencies(auth: FakeAuthRepository(signedIn: true)),
    );
    await tester.tap(find.text("Profile").first);
    await settle(tester);
    expect(find.text("Profile Details"), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, "First Name"),
      "Tikno",
    );
    await tester.tap(find.text("Update Profile"));
    await settle(tester);
    expect(find.text("Profile updated"), findsOneWidget);
    expect(find.textContaining("Tikno"), findsWidgets);
    await tester.ensureVisible(find.text("Send reset email"));
    await tester.pump();
    await tester.tap(find.text("Send reset email"));
    await settle(tester);
    expect(find.textContaining("Password reset email sent"), findsOneWidget);
    await close(tester);
  });

  testWidgets("settings page saves", (tester) async {
    final repo = FakeSettingsRepository();
    await pumpAdmin(
      tester,
      deps: adminTestDependencies(
        auth: FakeAuthRepository(signedIn: true),
        settings: repo,
      ),
    );
    await tester.tap(find.text("Settings").first);
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, "Tax Rate (%)"),
      "14",
    );
    await tester.pump();
    expect(find.textContaining("tax \$14.00"), findsOneWidget);
    await tester.tap(find.text("Save Settings"));
    await settle(tester);
    expect(repo.settings.taxRate, 14);
    expect(find.text("Settings saved"), findsOneWidget);
    await close(tester);
  });
}
