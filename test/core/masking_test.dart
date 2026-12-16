import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/common/widgets/texts/sensitive_text.dart';
import 'package:yas_martix/core/helpers/masking.dart';

void main() {
  group("Masking", () {
    test("email keeps two letters and the ending only", () {
      expect(Masking.email("yassin@yasmartix.com"), "ya••••@•••.com");
      expect(Masking.email("a@b.eg"), "a••••@•••.eg");
      expect(Masking.email("not-an-email"), "••••••");
      expect(Masking.email(""), "");
    });

    test("phone keeps the last three digits", () {
      expect(Masking.phone("+20 101 234 5678"), "•••••••••678");
      expect(Masking.phone("12"), "••");
      expect(Masking.phone(""), "");
    });

    test("street is hidden completely", () {
      expect(Masking.street("12 Tahrir Street"), "••••••••");
      expect(Masking.street("  "), "");
    });
  });

  testWidgets("SensitiveText is masked until the eye is tapped", (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SensitiveText(
            "01012345678",
            kind: SensitiveKind.phone,
            suffix: " (home)",
          ),
        ),
      ),
    );
    expect(find.text("••••••••678 (home)"), findsOneWidget);
    expect(find.textContaining("0101"), findsNothing);

    await tester.tap(find.byIcon(Iconsax.eye));
    await tester.pump();
    expect(find.text("01012345678 (home)"), findsOneWidget);

    await tester.tap(find.byIcon(Iconsax.eye_slash));
    await tester.pump();
    expect(find.textContaining("0101"), findsNothing);
  });

  testWidgets("a SensitiveText that can't be revealed has no button", (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SensitiveText(
            "a@b.com",
            kind: SensitiveKind.email,
            revealable: false,
          ),
        ),
      ),
    );
    expect(find.byType(IconButton), findsNothing);
    expect(find.text("a••••@•••.com"), findsOneWidget);
  });
}
