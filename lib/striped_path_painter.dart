import 'dart:math';

import 'package:flutter/material.dart';

class StripedPathPainter extends CustomPainter {
  final Path path;
  final Color color;
  final double stripeWidth;
  final double rotationAngle;
  final double opacity;

  StripedPathPainter({
    required this.path,
    this.color = Colors.black,
    this.stripeWidth = 10.0,
    this.rotationAngle = 45.0, // Default to 45 degrees
    this.opacity = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipPath(path); // Clip the drawing area to the given path
    canvas.save();
    _drawStripes(canvas, size);
    canvas.restore();

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 1.0/8.0,
    );
  }

  void _drawStripes(Canvas canvas, Size size) {
    canvas.clipPath(path); // Clip the drawing area to the given path

    Rect rect = path.getBounds();
    double rectWidth = rect.width;
    double rectHeight = rect.height;

    double stripeWidth = 1.0; // Vereinfacht von 8.0/8.0
    double gapWidth = stripeWidth; // Abstand zwischen Streifen ist gleich der Streifenbreite
    double rotationAngleDegrees = 45.0;

    Paint stripePaint = Paint()
      ..color = color.withAlpha(128)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stripeWidth;

    // Verschieben Sie den Ursprung des Canvas in die Mitte des Rechtecks
    // und rotieren Sie den Canvas. Das Zeichnen der Linien wird dadurch einfacher.
    canvas.translate(rect.center.dx, rect.center.dy);
    canvas.rotate(rotationAngleDegrees * (pi / 180));

    // Die maximale Länge, die eine Linie haben muss, um das Rechteck nach der Rotation
    // sicher abzudecken, ist die Diagonale des Rechtecks.
    // Aber da wir jetzt im rotierten System zeichnen, ist es einfacher,
    // Linien zu zeichnen, die länger sind als die längste Seite.
    double lineLength = rectWidth + rectHeight; // Eine sichere Überabschätzung

    // Die Anzahl der Schritte (Streifen + Lücken) hängt von der Diagonale ab,
    // projiziert auf die Achse senkrecht zu den Streifen.
    // Eine einfachere Obergrenze ist wieder die Diagonale.
    double iterationRange = (rectWidth + rectHeight) / 2; // Iteriere über die halbe "kombinierte" Größe

    for (double offset = -iterationRange;
    offset <= iterationRange;
    offset += stripeWidth + gapWidth) {
      // Zeichne horizontale Linien im rotierten Koordinatensystem.
      // Die Linien werden von links (-lineLength / 2) nach rechts (+lineLength / 2)
      // auf der Höhe 'offset' gezeichnet.
      canvas.drawLine(
        Offset(-lineLength / 2, offset),
        Offset(lineLength / 2, offset),
        stripePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
