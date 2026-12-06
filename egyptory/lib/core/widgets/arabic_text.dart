import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Arabic content (poster titles, `nameAr`, Arabic narration). The app UI is
/// English only; Arabic appears only as content, so each Arabic run carries its
/// own direction instead of relying on the app locale.
///
/// - Explicit `Directionality(textDirection: rtl)` on this text only.
/// - [display] is Reem Kufi (poster and postcard titles); otherwise Cairo.
/// - Letter spacing is always 0 and the text is never uppercased.
class ArabicText extends StatelessWidget {
  const ArabicText(
    this.text, {
    super.key,
    this.display = false,
    this.size,
    this.color,
    this.weight,
    this.height,
    this.maxLines,
    this.textAlign,
  });

  final String text;

  /// Display (Reem Kufi) for titles; body (Cairo) for narration and names.
  final bool display;
  final double? size;
  final Color? color;
  final FontWeight? weight;
  final double? height;
  final int? maxLines;

  /// Defaults to [TextAlign.start] in the Arabic (right-to-left) direction, so
  /// the text sits on the right.
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.nileNavy;
    final style = display
        ? AppTextStyles.headline('ar', size: size ?? 28, color: c)
        : AppTextStyles.body('ar', size: size ?? 14, weight: weight ?? FontWeight.w600, color: c, height: height ?? 1.6);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Text(
        text,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
        textAlign: textAlign,
        style: style,
      ),
    );
  }
}
