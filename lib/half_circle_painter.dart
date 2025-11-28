import 'dart:math' as math;

import 'package:flutter/material.dart';

class HalfCirclePainter extends CustomPainter {
  final bool isDrawingWithTransparency;
  final double daySize;
  final bool isCurrentDay;

  HalfCirclePainter({required this.daySize, this.isCurrentDay = false, this.isDrawingWithTransparency = false});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = daySize / 2;

    final whitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = isDrawingWithTransparency ? const Color(0xFFEBF0F8) : const Color(0xFFBDCDE7)
      ..style = PaintingStyle.fill;

    // Draw solid border around white circle
    canvas.drawCircle(center, radius, borderPaint);

    // Draw white inner circle
    canvas.drawCircle(center, radius / 2, whitePaint);

    // Draw half white circle (top half)
    final fullRect = Rect.fromCircle(center: center, radius: radius - 4);
    final arcPath = Path()..addArc(fullRect, -math.pi / 2, math.pi);
    canvas.drawPath(arcPath, whitePaint);

    // Draw dotted border if current day
    if (isCurrentDay) {
      final dotPaint = Paint()
        ..color = const Color(0xFF324fa3)
        ..style = PaintingStyle.fill;

      const int dotCount = 30;
      final double dotRadius = 2.0;
      final double angleStep = 2 * math.pi / dotCount;

      for (int i = 0; i < dotCount; i++) {
        final double angle = i * angleStep;
        final double dx = center.dx + (radius - 2) * math.cos(angle);
        final double dy = center.dy + (radius - 2) * math.sin(angle);
        canvas.drawCircle(Offset(dx, dy), dotRadius, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}