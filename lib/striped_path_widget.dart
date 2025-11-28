import 'package:flutter/material.dart';

import 'striped_path_painter.dart';

class StripedPathWidget extends StatelessWidget {
  final double width;
  final double height;
  final Path path;
  final double opacity;
  const StripedPathWidget({super.key, required this.width, required this.height, required this.path, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: StripedPathPainter(
        path: path,
        color: Color(0xffe8e288),// yellow
        // color: Color(0xffff3a4d), // red
        opacity: opacity,
        stripeWidth: 2,
        rotationAngle: 45, // Custom rotation angle in degrees
      ),
    );
  }
}
