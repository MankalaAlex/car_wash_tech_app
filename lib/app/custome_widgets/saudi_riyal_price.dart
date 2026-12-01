import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Money amount rendered with the official Saudi Riyal symbol (SVG image)
/// instead of a "SAR" / "₹" text suffix.
///
/// Usage:
/// ```dart
/// SaudiRiyalPrice(
///   "150.00",
///   style: TextStyle(fontSize: 18, color: Colors.blue),
/// )
/// ```
///
/// The symbol is tinted with the resolved text colour (via a `srcIn` colour
/// filter) so it blends with prices rendered in different colours, and it is
/// sized from the font size so it always matches the surrounding text.
class SaudiRiyalPrice extends StatelessWidget {
  /// Asset path of the Saudi Riyal glyph.
  static const String symbolAsset = 'assets/app_icon/Saudi_Riyal_Symbol.svg';

  /// width / height ratio of the SVG `viewBox` (1124.14 x 1256.39).
  static const double _symbolAspectRatio = 1124.14 / 1256.39;

  /// Amount exactly as the API returns it, e.g. `"150"` or `"150.00"`.
  final String amount;

  /// Style of the amount. [fontSize] also drives the symbol size.
  final TextStyle? style;

  /// Colour of both the amount and the symbol (overrides [style]).
  final Color? color;

  /// Explicit symbol height in logical pixels (defaults to the font size).
  final double? symbolSize;

  /// Draw the symbol before the amount instead of after it.
  final bool symbolFirst;

  /// Gap between the amount and the symbol.
  final double spacing;

  const SaudiRiyalPrice(
    this.amount, {
    super.key,
    this.style,
    this.color,
    this.symbolSize,
    this.symbolFirst = false,
    this.spacing = 4,
  });

  @override
  Widget build(BuildContext context) {
    final baseStyle = DefaultTextStyle.of(context).style;
    final textStyle = (style == null ? baseStyle : baseStyle.merge(style))
        .copyWith(color: color);

    // Respect the user's font scaling, same as a regular Text would.
    final symbolHeight = symbolSize ??
        MediaQuery.textScalerOf(context).scale(textStyle.fontSize ?? 14);

    final symbol = SvgPicture.asset(
      symbolAsset,
      height: symbolHeight,
      width: symbolHeight * _symbolAspectRatio,
      colorFilter: textStyle.color == null
          ? null
          : ColorFilter.mode(textStyle.color!, BlendMode.srcIn),
    );

    final text = Text(amount, style: textStyle);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: symbolFirst
          ? <Widget>[symbol, SizedBox(width: spacing), text]
          : <Widget>[text, SizedBox(width: spacing), symbol],
    );
  }
}
