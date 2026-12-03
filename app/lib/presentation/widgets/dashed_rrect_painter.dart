import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// A CSS `border: <width> dashed <color>` with rounded corners, which
/// [BoxDecoration] cannot draw.
class DashedRRectPainter extends CustomPainter {
  const DashedRRectPainter({required this.color, required this.width, required this.radius});

  final Color color;
  final double width;
  final double radius;

  /// Measured from the handoff screenshots: a 1.5 px dashed border runs
  /// dashes of 3 and gaps of 2, a 5 px rhythm.
  double get _dash => width * 2;
  double get _gap => width * 4 / 3;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = width / 2;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(inset, inset, size.width - width, size.height - width),
      Radius.circular(radius - inset),
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    for (final metric in (Path()..addRRect(rect)).computeMetrics()) {
      canvas.drawPath(_dashes(metric), paint);
    }
  }

  ui.Path _dashes(ui.PathMetric metric) {
    final path = Path();
    for (var d = 0.0; d < metric.length; d += _dash + _gap) {
      path.addPath(metric.extractPath(d, (d + _dash).clamp(0, metric.length)), Offset.zero);
    }
    return path;
  }

  @override
  bool shouldRepaint(DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.width != width || oldDelegate.radius != radius;
}
