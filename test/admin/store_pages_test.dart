import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/admin/features/pages/cubit/store_pages_cubit.dart';
import 'package:yas_martix/core/data/models/store_page.dart';
import 'package:yas_martix/core/data/repositories/pages/store_pages_repository.dart';

import '../helpers/app_test_harness.dart';
import '../helpers/fake_backend.dart';
import 'admin_screens_test.dart' show close, pumpAdmin;

class _MemoryPages implements StorePagesRepository {
  final Map<String, StorePage> saved = {};

  @override
  Future<StorePage> fetch(String id) async =>
      saved[id] ?? StorePage.fromJson(id, null);

  @override
  Future<void> save(StorePage page) async => saved[page.id] = page;
}

void main() {
  test("pages start with their default text and save edits", () async {
    final repo = _MemoryPages();
    final cubit = StorePagesCubit(repository: repo);
    await cubit.load();
    expect(cubit.state.pages.map((p) => p.id), StorePage.ids);
    expect(cubit.state.pages.first.body, isNotEmpty);

    await cubit.save("terms", title: "", body: "x");
    expect(cubit.state.errorMessage, "Enter the page title.");
    await cubit.save("terms", title: "Terms", body: "Short");
    expect(cubit.state.errorMessage, contains("at least 20"));

    await cubit.save(
      "terms",
      title: "Terms of Sale",
      body: "# Orders\nEvery order is checked before it ships.",
    );
    expect(repo.saved["terms"]!.title, "Terms of Sale");
    expect(cubit.state.saved?.id, "terms");
  });

  test("an empty or missing page falls back to the default", () {
    final page = StorePage.fromJson("privacy", {"title": " ", "body": ""});
    expect(page.title, "Privacy Policy");
    expect(page.body, StorePage.defaults["privacy"]!.body);
  });

  testWidgets("edit a page in the panel", (tester) async {
    final repo = _MemoryPages();
    await pumpAdmin(
      tester,
      deps: adminTestDependencies(
        auth: FakeAuthRepository(signedIn: true),
        pages: repo,
      ),
    );
    await tester.tap(find.text("Store Pages").first);
    await settle(tester);
    expect(find.text("Shipping & Returns"), findsOneWidget);
    await tester.tap(find.byTooltip("Edit About Yas Martix"));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, "Page Text"),
      "# Who we are\nA small team in Cairo that loves good shoes.",
    );
    await settle(tester);
    // The preview follows the text.
    expect(find.text("Who we are"), findsOneWidget);
    await tester.tap(find.text("Save Page"));
    await settle(tester);
    expect(repo.saved["about"]!.body, startsWith("# Who we are"));
    expect(find.text("Page saved"), findsOneWidget);
    await close(tester);
  });
}
