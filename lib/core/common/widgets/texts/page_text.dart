import 'package:flutter/material.dart';
import 'package:yas_martix/core/constants/sizes.dart';

/// A store page body: "# " lines are headings, blank lines split
/// paragraphs. Used by the app and by the admin preview.
class PageText extends StatelessWidget {
  final String body;

  const PageText(this.body, {super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final blocks = <Widget>[];
    for (final raw in body.split(RegExp(r"\n\s*\n|\n(?=# )"))) {
      final block = raw.trim();
      if (block.isEmpty) continue;
      if (block.startsWith("# ")) {
        final lines = block.split("\n");
        blocks.add(
          Padding(
            padding: EdgeInsets.only(
              top: blocks.isEmpty ? 0 : YSizes.spaceBtwSections,
              bottom: YSizes.sm,
            ),
            child: Text(lines.first.substring(2), style: textTheme.titleMedium),
          ),
        );
        if (lines.length > 1) {
          blocks.add(
            Text(lines.skip(1).join("\n"), style: textTheme.bodyMedium),
          );
        }
      } else {
        blocks.add(
          Padding(
            padding: EdgeInsets.only(top: blocks.isEmpty ? 0 : YSizes.sm),
            child: Text(block, style: textTheme.bodyMedium),
          ),
        );
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: blocks,
    );
  }
}
