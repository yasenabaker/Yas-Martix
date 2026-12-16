import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// UI errors that don't throw but look broken (see docs/ISSUES_LOG.md
/// UI-01): text touching or spilling out of its button, labels cut off
/// in buttons and chips, and dark text on a selected chip.
List<String> uiProblems(WidgetTester tester) {
  final problems = <String>{};

  // On screen, after any scaling (e.g. a label inside a FittedBox).
  Rect rectOf(RenderBox box) => MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );

  Iterable<RenderParagraph> paragraphsIn(Element element) sync* {
    final found = <RenderParagraph>[];
    void visit(Element e) {
      final r = e.renderObject;
      if (e.widget is RichText && r is RenderParagraph && r.hasSize) {
        found.add(r);
      }
      e.visitChildren(visit);
    }

    element.visitChildren(visit);
    yield* found;
  }

  String text(RenderParagraph p) => p.text.toPlainText().trim();

  final buttons = find.byWidgetPredicate(
    (w) => w is ButtonStyleButton,
    skipOffstage: true,
  );
  for (final element in buttons.evaluate()) {
    final box = element.renderObject;
    if (box is! RenderBox || !box.hasSize || box.size.isEmpty) continue;
    final button = rectOf(box);
    for (final p in paragraphsIn(element)) {
      final label = text(p);
      if (label.isEmpty) continue;
      final r = rectOf(p);
      // Text must sit inside the button with some breathing room.
      if (r.left < button.left + 6 || r.right > button.right - 6) {
        problems.add('Button text "$label" touches or leaves its button');
      }
      if (p.didExceedMaxLines) {
        problems.add('Button text "$label" is cut off');
      }
    }
  }

  final chips = find.byWidgetPredicate(
    (w) => w is RawChip || w is FilterChip || w is ChoiceChip,
    skipOffstage: true,
  );
  for (final element in chips.evaluate()) {
    final widget = element.widget;
    final selected = switch (widget) {
      FilterChip(:final selected) => selected,
      ChoiceChip(:final selected) => selected,
      RawChip(:final selected) => selected,
      _ => false,
    };
    for (final p in paragraphsIn(element)) {
      final label = text(p);
      if (label.isEmpty) continue;
      if (p.didExceedMaxLines) problems.add('Chip "$label" is cut off');
      final color = _colorOf(p.text);
      if (selected) {
        if (color != null && color.computeLuminance() < 0.6) {
          problems.add('Selected chip "$label" has dark text');
        }
      } else if (Theme.of(element).brightness == Brightness.light &&
          color != null &&
          color.computeLuminance() > 0.8) {
        problems.add('Chip "$label" has white text on a light chip');
      }
    }
  }
  return problems.toList();
}

Color? _colorOf(InlineSpan span) {
  Color? found;
  span.visitChildren((s) {
    final c = s.style?.color;
    if (c != null) {
      found = c;
      return false;
    }
    return true;
  });
  return found ?? span.style?.color;
}
