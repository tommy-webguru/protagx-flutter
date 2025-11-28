import 'package:flutter/material.dart';

class PunchHoleOverlayPainter extends CustomPainter {
  final bool isMobile;
  final double padding;

  PunchHoleOverlayPainter({required this.padding, this.isMobile = false});

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 2.0;
    final rect = Offset.zero & size;

    // Paint for filled background
    final outerPaint = Paint()
      ..color = const Color(0xFFBDCDE7)
      ..style = PaintingStyle.fill;

    // Paint for the hole border
    final holeBorderPaint = Paint()
      ..color = const Color(0xFF13245B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    // Paint for transparent hole
    final punchPaint = Paint()
      ..blendMode = BlendMode.clear;

    // Paint for outer border (top + sides only)
    final outerBorderPaint = Paint()
      ..color = const Color(0xFF666666)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    // Inset rect to keep stroke inside the canvas
    final inset = strokeWidth;// / 2;

    final borderRect = Rect.fromLTWH(
      inset,
      inset + 1,
      size.width - strokeWidth * 2,
      size.height,
    );

    final rRect = RRect.fromRectAndCorners(
      borderRect,
      topLeft: Radius.circular(size.width / 2),
      topRight: Radius.circular(size.width / 2),
      bottomLeft: Radius.zero,
      bottomRight: Radius.zero,
    );

    final borderRectGrey = Rect.fromLTWH(
      1,
      2,
      size.width - 2,
      size.height - 3,
    );

    final rRectGrey = RRect.fromRectAndCorners(
      borderRectGrey,
      topLeft: Radius.circular(size.width / 2),
      topRight: Radius.circular(size.width / 2),
      bottomLeft: Radius.zero,
      bottomRight: Radius.zero,
    );

    final borderRectPunch = Rect.fromLTWH(
      inset + 16,
      inset + 16,
      size.width - strokeWidth * 2 - (2 * 16),
      size.height - (2 * 16),
    );

    final rRectPunch = RRect.fromRectAndCorners(
      borderRectPunch,
      topLeft: Radius.circular(size.width / 2),
      topRight: Radius.circular(size.width / 2),
      bottomLeft: Radius.circular(size.width / 4),
      bottomRight: Radius.circular(size.width / 4),
    );

    final borderRectPunchOutline = Rect.fromLTWH(
      16,
      16,
      size.width - strokeWidth * 2 - (2 * 16 - 2 * inset),
      size.height - (2 * 16 - 2 * inset),
    );

    final rRectPunchOutline = RRect.fromRectAndCorners(
      borderRectPunchOutline,
      topLeft: Radius.circular(size.width / 2),
      topRight: Radius.circular(size.width / 2),
      bottomLeft: Radius.circular(size.width / 4),
      bottomRight: Radius.circular(size.width / 4),
    );

    final borderRectPunchMobile = Rect.fromLTWH(
      inset + 6,
      inset + 6,
      size.width - strokeWidth * 2 - (2 * 6),
      size.height - (2 * 6),
    );

    final rRectPunchMobile = RRect.fromRectAndCorners(
      borderRectPunchMobile,
      topLeft: Radius.circular(size.width / 2),
      topRight: Radius.circular(size.width / 2),
      bottomLeft: Radius.circular(size.width / 8),
      bottomRight: Radius.circular(size.width / 8),
    );

    // 1. Draw overlay background
    canvas.saveLayer(rect, Paint());

    canvas.drawRRect(rRectGrey, outerBorderPaint);

    canvas.drawRRect(rRect, outerPaint);

    if (!isMobile) {
      canvas.drawRRect(rRectPunchOutline, holeBorderPaint);
    }

    canvas.drawRRect(isMobile ? rRectPunchMobile: rRectPunch, punchPaint);

    // 2. Punch transparent hole in center
    // final center = Offset(size.width / 2 + inset, size.height / 2);
    // draw the punched hole circle at Offset(centerX, centerY + 4) so it's visually aligned.
    final center = Offset(size.width / 2, (size.height + padding - 2) / 2 + 0);
    final holeRadius = (size.width / 2) - (isMobile ? 6.0 : 16.0);
    //canvas.drawCircle(center, holeRadius, punchPaint);

    // 3. Draw hole border ring
    if (!isMobile) {
      // canvas.drawCircle(center, holeRadius, holeBorderPaint);
    }

    canvas.restore();

    // 4. Draw outer border (top + sides only)
    final path = Path()
      ..moveTo(inset, size.height)
      ..lineTo(inset, (size.width) / 2)
      ..arcToPoint(Offset((size.width - inset), size.width),
        radius: Radius.circular(size.width / 2 - strokeWidth * 2),
        clockwise: true,
      )
      ..lineTo((size.width - inset), size.height);

    //canvas.drawPath(path, outerBorderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}