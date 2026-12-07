import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// The Egyptory map-pin mark (docs/logo/egyptory_mark_*.svg), drawn with a
/// [CustomPainter] on the SVG's 120 x 120 artboard so no SVG package is needed.
///
/// [onDark] gives the white-pin variant for navy backgrounds.
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 40, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Egyptory',
        image: true,
        child: ExcludeSemantics(
          child: CustomPaint(size: Size.square(size), painter: _LogoPainter(onDark: onDark)),
        ),
      );
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter({required this.onDark});

  final bool onDark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 120, size.height / 120);

    final pin = Path()
      ..moveTo(60, 6)
      ..cubicTo(35, 6, 18, 25, 18, 48)
      ..cubicTo(18, 77, 60, 114, 60, 114)
      ..cubicTo(60, 114, 102, 77, 102, 48)
      ..cubicTo(102, 25, 85, 6, 60, 6)
      ..close();
    canvas.drawPath(pin, Paint()..color = onDark ? AppColors.white : AppColors.nileNavy);
    canvas.drawCircle(const Offset(60, 52), 29, Paint()..color = AppColors.sunGold);

    final navy = Paint()..color = AppColors.nileNavy;
    canvas.drawPath(
      Path()
        ..moveTo(45, 40)
        ..quadraticBezierTo(60, 24, 75, 40)
        ..lineTo(71, 47)
        ..lineTo(49, 47)
        ..close(),
      navy,
    );
    canvas.drawRect(const Rect.fromLTWH(51, 47, 18, 4), navy);
    canvas.drawPath(
      Path()
        ..moveTo(52, 51)
        ..lineTo(68, 51)
        ..lineTo(69.5, 76)
        ..lineTo(50.5, 76)
        ..close(),
      navy,
    );
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(43, 76, 34, 6), const Radius.circular(1.5)), navy);

    final line = Paint()
      ..color = AppColors.sunGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final x in [56.0, 60.0, 64.0]) {
      canvas.drawLine(Offset(x, 55), Offset(x, 73), line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.onDark != onDark;
}

/// Mark plus the "EGYPTORY" wordmark (Bebas Neue, letter-spacing 2). 22px on the
/// sign-in screens, 28px white on Welcome. The brand name is Latin in both
/// languages, so it is not translated.
class LogoWordmark extends StatelessWidget {
  const LogoWordmark({super.key, this.fontSize = 22, this.onDark = false, this.markSize});

  final double fontSize;
  final bool onDark;

  /// Pin size. The wireframes use 32 beside the 22px wordmark and 38 beside 28.
  final double? markSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LogoMark(size: markSize ?? fontSize * 1.45, onDark: onDark),
        const SizedBox(width: 8),
        ExcludeSemantics(
          child: Text(
            'EGYPTORY',
            style: AppTextStyles.headline('en', size: fontSize, color: onDark ? AppColors.white : AppColors.nileNavy, letterSpacing: 2),
          ),
        ),
      ],
    );
  }
}

/// The Egyptory logo lockup (mark + EGYPTORY wordmark). Same widget as
/// [LogoWordmark]; use [LogoMark] when only the pin is needed.
typedef EgyptoryLogo = LogoWordmark;
