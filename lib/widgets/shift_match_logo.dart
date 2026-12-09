import 'package:flutter/material.dart';
import 'package:shiftmatch/theme/app_theme.dart';

class ShiftMatchLogo extends StatelessWidget {
  const ShiftMatchLogo({
    super.key,
    this.iconSize = 86,
    this.fontSize = 36,
  });

  final double iconSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size(iconSize * 1.15, iconSize),
          painter: _ShiftMatchMarkPainter(),
        ),
        const SizedBox(height: 14),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
            children: const [
              TextSpan(
                text: 'Shift',
                style: TextStyle(color: AppColors.textPrimary),
              ),
              TextSpan(
                text: 'Match',
                style: TextStyle(color: AppColors.primary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShiftMatchMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final primaryPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    final speedLinePaint = Paint()
      ..color = const Color(0xFF8C77FA)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = h * 0.068
      ..style = PaintingStyle.stroke;

    // Left motion speed lines
    canvas.drawLine(
      Offset(w * 0.14, h * 0.42),
      Offset(w * 0.25, h * 0.42),
      speedLinePaint,
    );
    canvas.drawLine(
      Offset(w * 0.06, h * 0.56),
      Offset(w * 0.24, h * 0.56),
      speedLinePaint,
    );
    canvas.drawLine(
      Offset(w * 0.15, h * 0.70),
      Offset(w * 0.25, h * 0.70),
      speedLinePaint,
    );

    // Calendar body tilted slightly for dynamic feel
    canvas.save();
    canvas.translate(w * 0.58, h * 0.52);
    canvas.rotate(-0.08);
    canvas.translate(-w * 0.58, -h * 0.52);

    // Binding tabs
    final tabW = w * 0.08;
    final tabH = h * 0.15;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.40, h * 0.08, tabW, tabH),
        Radius.circular(tabW * 0.45),
      ),
      primaryPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.67, h * 0.08, tabW, tabH),
        Radius.circular(tabW * 0.45),
      ),
      primaryPaint,
    );

    // Calendar outer frame
    final frameRect = Rect.fromLTWH(w * 0.29, h * 0.17, w * 0.57, h * 0.68);
    canvas.drawRRect(
      RRect.fromRectAndRadius(frameRect, Radius.circular(h * 0.14)),
      primaryPaint,
    );

    // White inner calendar page
    final innerRect = Rect.fromLTWH(w * 0.34, h * 0.31, w * 0.47, h * 0.48);
    canvas.drawRRect(
      RRect.fromRectAndRadius(innerRect, Radius.circular(h * 0.08)),
      Paint()..color = Colors.white,
    );

    // Clock ring inside page
    final center = Offset(w * 0.575, h * 0.55);
    final radius = h * 0.175;
    final clockPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.055
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, clockPaint);
    canvas.drawLine(
      center,
      Offset(center.dx, center.dy - radius * 0.55),
      clockPaint,
    );
    canvas.drawLine(
      center,
      Offset(center.dx + radius * 0.48, center.dy + radius * 0.28),
      clockPaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
