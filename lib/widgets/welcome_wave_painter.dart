import 'package:flutter/material.dart';

class WelcomeWavePainter extends CustomPainter {
  const WelcomeWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Back soft lavender wave
    final backPath = Path()
      ..moveTo(0, h * 0.24)
      ..quadraticBezierTo(w * 0.26, h * 0.04, w * 0.54, h * 0.16)
      ..quadraticBezierTo(w * 0.80, h * 0.28, w, h * 0.08)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawPath(
      backPath,
      Paint()..color = const Color(0xFFDAD2FF),
    );

    // Mid periwinkle wave
    final midPath = Path()
      ..moveTo(0, h * 0.34)
      ..quadraticBezierTo(w * 0.30, h * 0.46, w * 0.62, h * 0.24)
      ..quadraticBezierTo(w * 0.85, h * 0.10, w, h * 0.26)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawPath(
      midPath,
      Paint()..color = const Color(0xFFB3A3FF),
    );

    // Foreground rich purple gradient wave
    final frontPath = Path()
      ..moveTo(0, h * 0.48)
      ..quadraticBezierTo(w * 0.28, h * 0.32, w * 0.58, h * 0.46)
      ..quadraticBezierTo(w * 0.84, h * 0.58, w, h * 0.38)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final gradientPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF8368FF),
          Color(0xFF5B3DF5),
        ],
      ).createShader(Rect.fromLTWH(0, h * 0.32, w, h * 0.68));

    canvas.drawPath(frontPath, gradientPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
