import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../theme/app_colors.dart';

/// Where each part of the splash logo is in its animation, 0 to 1.
class LogoMarkProgress {
  const LogoMarkProgress({
    required this.stem,
    required this.stemVisible,
    required this.leaf,
    required this.check,
    required this.checkVisible,
    required this.sheen,
  });

  static const finished = LogoMarkProgress(stem: 1, stemVisible: true, leaf: 1, check: 1, checkVisible: true, sheen: 1);

  final double stem;
  final bool stemVisible;
  final double leaf;
  final double check;
  final bool checkVisible;
  final double sheen;
}

/// The Crop Doctor mark, drawn so its parts can animate separately
/// (handoff, "Splash": "Draw it with a CustomPainter so the stem and check
/// can be trimmed and the leaf scaled from its corner").
///
/// Geometry is the logo's 120 x 120 viewBox, scaled to the paint size.
class LogoMarkPainter extends CustomPainter {
  const LogoMarkPainter(this.progress);

  final LogoMarkProgress progress;

  static const viewBox = 120.0;

  /// Bottom-left of the leaf's tight bounding box: CSS `transform-box:
  /// fill-box; transform-origin: 0% 100%` measures the curve, not its
  /// control points.
  static const _leafOrigin = Offset(25.058, 96.217);
  static const _leafStartScale = 0.4;

  static final stemPath = Path()
    ..moveTo(30, 91)
    ..cubicTo(25, 97, 20, 102, 13, 108);

  static final leafPath = Path()
    ..moveTo(27, 95)
    ..cubicTo(17, 56, 46, 21, 105, 15)
    ..cubicTo(101, 71, 68, 103, 27, 95)
    ..close();

  static final checkPath = Path()
    ..moveTo(41, 64)
    ..lineTo(55, 78)
    ..lineTo(86, 40);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / viewBox, size.height / viewBox);
    if (progress.stemVisible) {
      _drawTrimmed(canvas, stemPath, progress.stem, AppColors.ink, 7, StrokeJoin.miter);
    }
    _drawLeaf(canvas);
    if (progress.checkVisible) {
      _drawTrimmed(canvas, checkPath, progress.check, AppColors.lime, 9.5, StrokeJoin.round);
    }
    canvas.restore();
  }

  void _drawLeaf(Canvas canvas) {
    final scale = _leafStartScale + (1 - _leafStartScale) * progress.leaf;
    canvas.save();
    canvas.translate(_leafOrigin.dx, _leafOrigin.dy);
    canvas.scale(scale);
    canvas.translate(-_leafOrigin.dx, -_leafOrigin.dy);
    canvas.drawPath(leafPath, Paint()..color = AppColors.ink);
    canvas.restore();
    _drawSheen(canvas);
  }

  /// A 34 x 140 white band, skewed -22deg, swept from x -70 to 190 and clipped
  /// to the leaf (at rest size: the sheen starts after the leaf has grown).
  void _drawSheen(Canvas canvas) {
    final dx = -70 + 260 * progress.sheen;
    canvas.save();
    canvas.clipPath(leafPath);
    canvas.translate(dx, 0);
    canvas.skew(math.tan(-22 * math.pi / 180), 0);
    const band = Rect.fromLTWH(0, -10, 34, 140);
    canvas.drawRect(
      band,
      Paint()
        ..shader = const LinearGradient(
          colors: [AppColors.clearWhite, AppColors.splashSheen, AppColors.clearWhite],
        ).createShader(band),
    );
    canvas.restore();
  }

  /// SVG `stroke-dashoffset` 1 -> 0 on a `pathLength="1"` path: the stroke
  /// grows from its start point.
  static void _drawTrimmed(Canvas canvas, Path path, double t, Color color, double width, StrokeJoin join) {
    if (t <= 0) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = join;
    if (t >= 1) {
      canvas.drawPath(path, paint);
      return;
    }
    final total = path.computeMetrics().fold<double>(0, (sum, m) => sum + m.length);
    var remaining = total * t;
    final trimmed = Path();
    for (final metric in path.computeMetrics()) {
      if (remaining <= 0) break;
      trimmed.addPath(metric.extractPath(0, math.min(remaining, metric.length)), Offset.zero);
      remaining -= metric.length;
    }
    canvas.drawPath(trimmed, paint);
  }

  @override
  bool shouldRepaint(LogoMarkPainter oldDelegate) => oldDelegate.progress != progress;
}
