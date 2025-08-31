import 'package:flutter/material.dart';

/// Mixin that provides utility methods for preventing overflow in widgets
mixin OverflowPreventionMixin {
  /// Creates a Row that prevents overflow by wrapping children in Flexible widgets
  Widget safeRow({
    required List<Widget> children,
    MainAxisAlignment mainAxisAlignment = MainAxisAlignment.start,
    CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center,
    MainAxisSize mainAxisSize = MainAxisSize.max,
  }) {
    return Row(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: children.map((child) {
        // Wrap non-Flexible widgets in Flexible
        if (child is Flexible || child is Expanded) {
          return child;
        }
        return Flexible(child: child);
      }).toList(),
    );
  }

  /// Creates a Column that prevents overflow by wrapping in SingleChildScrollView when needed
  Widget safeColumn({
    required List<Widget> children,
    MainAxisAlignment mainAxisAlignment = MainAxisAlignment.start,
    CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center,
    MainAxisSize mainAxisSize = MainAxisSize.max,
    bool scrollable = true,
  }) {
    final column = Column(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: children,
    );

    if (scrollable) {
      return SingleChildScrollView(
        child: column,
      );
    }
    return column;
  }

  /// Creates a Text widget with proper overflow handling
  Widget safeText(
    String text, {
    TextStyle? style,
    TextAlign? textAlign,
    int? maxLines = 1,
    TextOverflow overflow = TextOverflow.ellipsis,
    bool softWrap = true,
  }) {
    return Text(
      text,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
    );
  }

  /// Creates a responsive text that scales down when needed
  Widget responsiveText(
    String text, {
    TextStyle? style,
    TextAlign? textAlign,
    int? maxLines,
    double minFontSize = 8.0,
    double maxFontSize = double.infinity,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: _getAlignment(textAlign),
          child: Text(
            text,
            style: style,
            textAlign: textAlign,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }

  /// Creates a Container with responsive sizing
  Widget responsiveContainer({
    required Widget child,
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    Decoration? decoration,
    double maxWidth = double.infinity,
    double maxHeight = double.infinity,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveWidth = width?.clamp(0.0, constraints.maxWidth);
        final effectiveHeight = height?.clamp(0.0, constraints.maxHeight);

        return Container(
          width: effectiveWidth,
          height: effectiveHeight,
          padding: padding,
          margin: margin,
          decoration: decoration,
          constraints: BoxConstraints(
            maxWidth: maxWidth.clamp(0.0, constraints.maxWidth),
            maxHeight: maxHeight.clamp(0.0, constraints.maxHeight),
          ),
          child: child,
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
