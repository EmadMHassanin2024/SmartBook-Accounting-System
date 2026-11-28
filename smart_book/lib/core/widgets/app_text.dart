import 'package:flutter/material.dart';
import '../localization/language.dart';
import '../theme/app_colors.dart';

class AppText extends StatelessWidget {
  final String? text;
  final String? textKey;
  final bool _translate;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? color;
  final String? fontFamily;
  final double? height;

  const AppText({
    super.key,
    this.textKey,
    this.text,
    bool translate = true,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.fontSize,
    this.fontWeight,
    this.color,
    this.fontFamily,
    this.height,
  })  : assert(
  textKey != null || text != null,
  'يجب تمرير textKey أو text على الأقل',
  ),
        _translate = translate;

  const AppText.raw(
      String rawText, {
        super.key,
        this.style,
        this.textAlign,
        this.maxLines,
        this.overflow,
        this.fontSize,
        this.fontWeight,
        this.color,
        this.fontFamily,
        this.height,
      })  : text = rawText,
        textKey = null,
        _translate = false;

  const AppText.title(
      this.textKey, {
        super.key,
        this.text,
        bool translate = true,
        this.style,
        this.textAlign,
        this.maxLines = 1,
        this.overflow = TextOverflow.ellipsis,
        this.fontSize = 18,
        this.fontWeight = FontWeight.bold,
        this.color = AppColors.textPrimary,
        this.fontFamily,
        this.height,
      })  : assert(
  textKey != null || text != null,
  'يجب تمرير textKey أو text على الأقل',
  ),
        _translate = translate;

  const AppText.body(
      this.textKey, {
        super.key,
        this.text,
        bool translate = true,
        this.style,
        this.textAlign,
        this.maxLines,
        this.overflow,
        this.fontSize = 14,
        this.fontWeight = FontWeight.normal,
        this.color = AppColors.textPrimary,
        this.fontFamily,
        this.height,
      })  : assert(
  textKey != null || text != null,
  'يجب تمرير textKey أو text على الأقل',
  ),
        _translate = translate;

  const AppText.caption(
      this.textKey, {
        super.key,
        this.text,
        bool translate = true,
        this.style,
        this.textAlign,
        this.maxLines = 1,
        this.overflow = TextOverflow.ellipsis,
        this.fontSize = 12,
        this.fontWeight = FontWeight.w500,
        this.color = AppColors.textSecondary,
        this.fontFamily,
        this.height,
      })  : assert(
  textKey != null || text != null,
  'يجب تمرير textKey أو text على الأقل',
  ),
        _translate = translate;

  @override
  Widget build(BuildContext context) {
    const String defaultFontFamily = 'Cairo';

    final baseStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontFamily: defaultFontFamily,
      color: AppColors.textPrimary,
    ) ??
        const TextStyle(
          fontFamily: defaultFontFamily,
          color: AppColors.textPrimary,
        );

    final effectiveStyle = baseStyle.merge(style).copyWith(
      fontSize: fontSize ?? style?.fontSize ?? baseStyle.fontSize,
      fontWeight: fontWeight ?? style?.fontWeight ?? baseStyle.fontWeight,
      color: color ?? style?.color ?? baseStyle.color,
      fontFamily: fontFamily ?? style?.fontFamily ?? baseStyle.fontFamily,
      height: height ?? style?.height ?? baseStyle.height,
    );

    final String resolvedText = (_translate && textKey != null)
        ? context.translate(textKey!)
        : (text ?? '');

    return Text(
      resolvedText,
      style: effectiveStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}