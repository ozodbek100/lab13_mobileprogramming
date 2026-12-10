import 'dart:math' as math;
import 'package:flutter/material.dart';

class DotsPainter extends CustomPainter {
  DotsPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const spacing = 36.0;
    for (var i = 0; i < 3; i++) {
      // each dot is shifted by 1/3 of a loop
      final s = math.sin((progress.value + i / 3) * 2 * math.pi);
      final radius = 8 + 4 * s; // between 4 and 12
      final x = size.width / 2 + (i - 1) * spacing;
      canvas.drawCircle(Offset(x, size.height / 2), radius, paint);
    }
  }

  @override
  bool shouldRepaint(DotsPainter oldDelegate) => oldDelegate.color != color;
}