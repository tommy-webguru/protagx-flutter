
import 'package:flutter/material.dart';

class FilledPathPainter extends CustomPainter {
  const FilledPathPainter({required this.path, required this.color});

  final Path path;
  final Color color;

  @override
  bool shouldRepaint(FilledPathPainter oldDelegate) => oldDelegate.path != path || oldDelegate.color != color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
        path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill
        ..blendMode = BlendMode.srcOver
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 1.0/8.0,
    );

  }

  @override
  bool hitTest(Offset position) {
    final Path hitTestPath = Path.from(path);
    hitTestPath.close();
    return hitTestPath.contains(position);
  }
}
