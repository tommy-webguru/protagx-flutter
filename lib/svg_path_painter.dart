import 'package:flutter/material.dart';

class SvgPathPainter extends CustomPainter {
  final List<Path> paths;
  final Function(int) onPathTap;
  final int selectedPathIndex;

  SvgPathPainter({required this.paths, required this.onPathTap, this.selectedPathIndex = -1});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint =
    Paint()
      ..color = Colors.blue.withValues(alpha: 0.3) // Semi-transparent overlay
      ..style = PaintingStyle.fill;

    final Paint selectedPaint =
    Paint()
      ..color = Colors.red.withValues(alpha: 0.5) // Highlight selected path
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int i = 0; i < paths.length; i++) {
      canvas.drawPath(paths[i], i == selectedPathIndex ? selectedPaint : paint);
    }
  }

  @override
  bool shouldRepaint(SvgPathPainter oldDelegate) => oldDelegate.selectedPathIndex != selectedPathIndex;
}