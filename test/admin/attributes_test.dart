import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/admin/features/products/presentation/widgets/variations_editor.dart';
import 'package:yas_martix/core/data/models/product_variation_model.dart';

/// Attributes as in the course: a name, values separated by "|", Add.
void main() {
  Future<
    ({
      List<String> Function() colors,
      List<String> Function() sizes,
      List<ProductVariationModel> Function() variations,
    })
  >
  pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var colors = <String>[];
    var sizes = <String>[];
    var variations = <ProductVariationModel>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) => VariationsEditor(
                colors: colors,
                sizes: sizes,
                variations: variations,
                onChanged: (c, s, v) => setState(() {
                  colors = c;
                  sizes = s;
                  variations = v;
                }),
              ),
            ),
          ),
        ),
      ),
    );
    return (
      colors: () => colors,
      sizes: () => sizes,
      variations: () => variations,
    );
  }

  Future<void> addAttribute(
    WidgetTester tester,
    String name,
    String values,
  ) async {
    await tester.tap(find.text("Attribute Name"));
    await tester.pumpAndSettle();
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, "Attributes"),
      values,
    );
    await tester.tap(find.text("Add"));
    await tester.pumpAndSettle();
  }

  testWidgets("values split on |, colours matched to the app's names", (
    tester,
  ) async {
    final form = await pump(tester);
    await addAttribute(tester, "Color", " green | BLACK |Green|| ");
    expect(form.colors(), ["Green", "Black"]);
    await addAttribute(tester, "Size", "30 | 32 | 34");
    expect(form.sizes(), ["30", "32", "34"]);
    expect(form.variations().length, 6);
    expect(find.text("Variations (6)"), findsOneWidget);
    expect(find.text("All Attributes"), findsOneWidget);
  });

  testWidgets("a colour the app can't draw is refused", (tester) async {
    final form = await pump(tester);
    await addAttribute(tester, "Color", "Green | Ultraviolet");
    expect(form.colors(), isEmpty);
    expect(find.textContaining("can't show Ultraviolet"), findsOneWidget);
  });

  testWidgets("a value without a name asks for the name", (tester) async {
    await pump(tester);
    await tester.enterText(find.widgetWithText(TextField, "Attributes"), "M");
    await tester.tap(find.text("Add"));
    await tester.pumpAndSettle();
    expect(find.text("Choose Color or Size first."), findsOneWidget);
  });

  testWidgets("Remove Variations asks, then clears everything", (tester) async {
    final form = await pump(tester);
    await addAttribute(tester, "Size", "S | M");
    await tester.tap(find.text("Remove Variations"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Remove"));
    await tester.pumpAndSettle();
    expect(form.sizes(), isEmpty);
    expect(form.variations(), isEmpty);
  });
}
