import 'package:flutter/material.dart';
import '../../../core/localization/language.dart'; // حسب مسار الترجمة عندك

class CustomText extends StatelessWidget {
  final String text;
  final bool isRaw;
  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? color;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  const CustomText(
      this.text, {
        super.key,
        this.fontSize,
        this.fontWeight,
        this.color,
        this.maxLines,
        this.overflow,
        this.textAlign,
      }) : isRaw = false;

  const CustomText.raw(
      this.text, {
        super.key,
        this.fontSize,
        this.fontWeight,
        this.color,
        this.maxLines,
        this.overflow,
        this.textAlign,
      }) : isRaw = true;

  @override
  Widget build(BuildContext context) {
    // الستايل الأساسي الافتراضي للتطبيق (غيره لخط تطبيقك الأساسي)
    final baseStyle = Theme.of(context).textTheme.bodyMedium ??
        const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: Colors.black87,
        );

    return Text(
      isRaw ? text : context.translate(text),
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
      style: baseStyle.copyWith(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      ),
    );
  }
}