import 'package:flutter/material.dart';

/// A text widget that automatically handles overflow by scaling down text
/// when it doesn't fit in the available space.
class ResponsiveText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final double minFontSize;
  final double maxFontSize;
  final bool softWrap;

  const ResponsiveText(
    this.text, {
    Key? key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.minFontSize = 8.0,
    this.maxFontSize = double.infinity,
    this.softWrap = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = style ?? DefaultTextStyle.of(context).style;
    final fontSize = effectiveStyle.fontSize ?? 14.0;
    final effectiveMaxFontSize =
        maxFontSize == double.infinity ? fontSize : maxFontSize;

    return LayoutBuilder(
      builder: (context, constraints) {
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: _getAlignment(textAlign),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: constraints.maxWidth,
              maxHeight: constraints.maxHeight,
            ),
            child: Text(
              text,
              style: effectiveStyle.copyWith(
                fontSize: effectiveMaxFontSize.clamp(
                    minFontSize, effectiveMaxFontSize),
              ),
              textAlign: textAlign,
              maxLines: maxLines,
              softWrap: softWrap,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
      },
    );
  }

  Alignment _getAlignment(TextAlign? textAlign) {
    switch (textAlign) {
      case TextAlign.left:
      case TextAlign.start:
        return Alignment.centerLeft;
      case TextAlign.right:
      case TextAlign.end:
        return Alignment.centerRight;
      case TextAlign.center:
        return Alignment.center;
      case TextAlign.justify:
        return Alignment.centerLeft;
      default:
        return Alignment.centerLeft;
    }
  }
}
