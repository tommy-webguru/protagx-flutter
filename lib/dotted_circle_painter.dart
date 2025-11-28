import 'dart:math' as math;

import 'package:flutter/material.dart';

class DottedCirclePainter extends CustomPainter {
  final double daySize;
  final bool isCurrentDay;
  final bool hasBackground;
  final bool isDrawingWithTransparency;

  DottedCirclePainter({required this.daySize, this.isCurrentDay = false, this.hasBackground = false, this.isDrawingWithTransparency = true});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = daySize / 2;

    final borderPaint = Paint()
      ..color = isDrawingWithTransparency ? const Color(0xFFEBF0F8) : const Color(0xFFBDCDE7)
      ..style = PaintingStyle.fill;

    if (hasBackground) {
      canvas.drawCircle(center, radius, borderPaint);
    }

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