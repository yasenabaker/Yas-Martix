import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:yas_martix/core/helpers/masking.dart';

/// Personal data shown masked, with an eye button to reveal it.
/// [revealable] false keeps it masked (tables, headers).
class SensitiveText extends StatefulWidget {
  final String value;
  final SensitiveKind kind;
  final TextStyle? style;
  final bool revealable;

  /// Shown around the value, e.g. city and country after the street.
  final String prefix, suffix;

  const SensitiveText(
    this.value, {
    super.key,
    required this.kind,
    this.style,
    this.revealable = true,
    this.prefix = "",
    this.suffix = "",
  });

  @override
  State<SensitiveText> createState() => _SensitiveTextState();
}

class _SensitiveTextState extends State<SensitiveText> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    if (widget.value.isEmpty) {
      return Text("${widget.prefix}-${widget.suffix}", style: widget.style);
    }
    final value = _shown
        ? widget.value
        : Masking.mask(widget.value, widget.kind);
    final text = Text(
      "${widget.prefix}$value${widget.suffix}",
      style: widget.style,
      overflow: TextOverflow.ellipsis,
      maxLines: 2,
    );
    if (!widget.revealable) return text;
    return Row(
      children: [
        Flexible(child: text),
        IconButton(
          tooltip: _shown ? "Hide" : "Show",
          visualDensity: VisualDensity.compact,
          iconSize: 18,
          onPressed: () => setState(() => _shown = !_shown),
          icon: Icon(_shown ? Iconsax.eye_slash : Iconsax.eye),
        ),
      ],
    );
  }
}
