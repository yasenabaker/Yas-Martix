import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/core/data/models/store_page.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';
import 'package:yas_martix/core/utils/local_storage/app_local_storage.dart';
import 'package:yas_martix/features/authentication/cubits/auth_cubit/auth_cubit.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_backend.dart';
import '../helpers/ui_checks.dart';

/// The profile's account and Help & Legal screens: none says "coming
/// soon", every one opens and shows content.
void main() {
  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = devices[2].size;
    tester.view.devicePixelRatio = 1;
    addTearDown(() => resetView(tester));
    await pumpApp(tester);
    await tester.tap(find.text("Profile").last);
    await settle(tester);
  }

  Future<void> openTile(WidgetTester tester, String title) async {
    final tile = find.text(title).first;
    await tester.scrollUntilVisible(
      tile,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(tile);
    await settle(tester);
  }

  Future<void> back(WidgetTester tester) async {
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await settle(tester);
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets("every Help & Legal page opens with its text", (tester) async {
    await start(tester);
    for (final id in StorePage.ids) {
      final page = StorePage.defaults[id]!;
      await openTile(tester, page.title);
      expect(find.text(page.title), findsWidgets);
      // The first heading of the page is shown.
      final heading = RegExp(
        r"^# (.+)$",
        multiLine: true,
      ).firstMatch(page.body)?.group(1);
      if (heading != null) expect(find.text(heading), findsOneWidget);
      expect(uiProblems(tester), isEmpty);
      await back(tester);
    }
    expect(find.textContaining("coming in the next version"), findsNothing);
    await finish(tester);
  });

  testWidgets("account screens open: payments, coupons, notifications, "
      "privacy", (tester) async {
    await start(tester);
    await openTile(tester, "Payment Methods");
    expect(find.text("Visa"), findsOneWidget);
    await back(tester);

    await openTile(tester, "My Coupons");
    expect(find.text("Codes you used"), findsOneWidget);
    await back(tester);

    await openTile(tester, "Notifications");
    expect(find.text("Order Updates"), findsOneWidget);
    // Turn "New products" on; it is saved for this account.
    await tester.tap(find.byType(Switch).last);
    await settle(tester);
    final context = tester.element(find.byType(Navigator).first);
    final uid = context.read<AuthCubit>().state.user?.id ?? "guest";
    expect(
      await context.read<AppLocalStorage>().readUserValue(
        uid,
        "notify_products",
      ),
      "1",
    );
    await back(tester);

    await openTile(tester, "Account Privacy");
    await tester.tap(find.text("Privacy Policy"));
    await settle(tester);
    expect(find.text("What we collect"), findsOneWidget);
    await finish(tester);
  });

  testWidgets("sign-up links open the privacy policy", (tester) async {
    tester.view.physicalSize = devices[2].size;
    tester.view.devicePixelRatio = 1;
    addTearDown(() => resetView(tester));
    await pumpApp(
      tester,
      initialRoute: AppRoutes.signUpScreen,
      dependencies: testDependencies(signedIn: false),
    );
    final link = find.byWidgetPredicate(
      (w) => w is RichText && w.text.toPlainText().contains("Privacy Policy"),
    );
    await tester.ensureVisible(link);
    await settle(tester);
    // Tap on the words "Privacy Policy".
    await tester.tapOnText(find.textRange.ofSubstring("Privacy Policy"));
    await settle(tester);
    expect(find.text("What we collect"), findsOneWidget);
    await finish(tester);
  });
}
