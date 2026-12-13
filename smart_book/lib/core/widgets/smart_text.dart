import 'package:flutter/material.dart';

class SmartText extends StatelessWidget {
  final String text;
  final Color? color;
  final TextStyle? style;
  final double? fontSize;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const SmartText(
      this.text, {
        super.key,
        this.style,
        this.fontSize,
        this.fontWeight,
        this.textAlign, this.maxLines, this.overflow,
        this.color,
      });

  @override
  Widget build(BuildContext context) {
    final effectiveStyle =
    (style ?? Theme.of(context).textTheme.bodyMedium ?? const TextStyle())
        .copyWith(
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
    );

    return Text(
      text,
      style: effectiveStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}