import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Screenshots never show personal data, not even fake demo data:
/// every email, phone number, street or masked value on screen is listed
/// in a JSON file beside the picture, and the showcase builder blurs it
/// (tools/screenshots/build_mostaql_set.py).
final _email = RegExp(r"[^\s@]+@[^\s@]+\.[A-Za-z]{2,}");
final _phone = RegExp(r"(\+|\b0)\d[\d\s-]{6,}\d\b");
final _street = RegExp(r"\b\d+\s+\w+.*\b(Street|St\.|Road|Rd\.|Avenue|Ave\.)");

/// The store's own public contact details are not personal data.
final _storeContact = RegExp(
  r"\b(support|privacy|info|hello)@yasmartix\.com\b|0100 000 0000",
);

bool isPersonal(String text) {
  final rest = text.replaceAll(_storeContact, "");
  return rest.contains("•") ||
      _email.hasMatch(rest) ||
      _phone.hasMatch(rest) ||
      _street.hasMatch(rest);
}

Future<void> writePrivacyRects(WidgetTester tester, String pngPath) async {
  final ratio = tester.view.devicePixelRatio;
  final rects = <List<int>>[];
  void add(RenderBox box) {
    if (!box.attached || !box.hasSize) return;
    final r = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    if (r.isEmpty) return;
    rects.add([
      (r.left * ratio).floor(),
      (r.top * ratio).floor(),
      (r.right * ratio).ceil(),
      (r.bottom * ratio).ceil(),
    ]);
  }

  // Only what is really on screen, not text hidden under a bar or sheet.
  for (final e in find.byType(RichText).hitTestable().evaluate()) {
    final text = (e.widget as RichText).text.toPlainText();
    if (isPersonal(text)) add(e.renderObject! as RenderBox);
  }
  for (final e in find.byType(EditableText).hitTestable().evaluate()) {
    final field = e.widget as EditableText;
    if (isPersonal(field.controller.text)) add(e.renderObject! as RenderBox);
  }
  final file = File(pngPath.replaceAll(RegExp(r"\.png$"), ".json"));
  await tester.runAsync(() async {
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(rects));
  });
}
