import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../../../motion/css_keyframes.dart';
import '../../../theme/app_colors.dart';
import 'foliage_data.dart';

/// Paints the sign-in foliage with each group swaying about its own pivot.
///
/// Fitted like SVG `preserveAspectRatio="xMidYMin slice"`: scaled to cover,
/// centred horizontally, pinned to the top; [shiftY] is the extra CSS
/// translateY the short (sign-up) header applies.
class FoliagePainter extends CustomPainter {
  FoliagePainter({required this.seconds, this.shiftY = 0}) : super(repaint: seconds);

  final ValueListenable<double> seconds;
  final double shiftY;

  @override
  void paint(Canvas canvas, Size size) {
    final t = seconds.value;
    final scale = math.max(size.width / Foliage.viewBox.width, size.height / Foliage.viewBox.height);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate((size.width - Foliage.viewBox.width * scale) / 2, shiftY);
    canvas.scale(scale);
    _paintSun(canvas);
    for (final group in Foliage.groups) {
      _paintGroup(canvas, group, t);
    }
    _paintSeeds(canvas, t);
    canvas.restore();
  }

  void _paintSun(Canvas canvas) {
    final rect = Rect.fromCircle(center: Foliage.sunCenter, radius: Foliage.sunRadius);
    canvas.drawCircle(
      Foliage.sunCenter,
      Foliage.sunRadius,
      Paint()
        ..shader = const RadialGradient(colors: [AppColors.foliageSun, AppColors.foliageSunEdge]).createShader(rect),
    );
  }

  void _paintGroup(Canvas canvas, FoliageGroup group, double t) {
    final angle = group.degrees * CssLoop.midpoint(t, group.period, offset: group.offset) * math.pi / 180;
    canvas.save();
    canvas.translate(group.pivot.dx, group.pivot.dy);
    canvas.rotate(angle);
    canvas.translate(-group.pivot.dx, -group.pivot.dy);
    for (final leaf in group.leavesBefore) {
      _paintLeaf(canvas, leaf);
    }
    if (group.stem != null) {
      canvas.drawPath(
        group.stem!,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = group.stemWidth
          ..strokeCap = StrokeCap.round
          ..color = group.stemColor!,
      );
    }
    for (final leaf in group.leaves) {
      _paintLeaf(canvas, leaf);
    }
    for (final dot in group.dots) {
      canvas.drawCircle(Offset(dot.x, dot.y), dot.radius, Paint()..color = dot.color);
    }
    canvas.restore();
  }

  static void _paintLeaf(Canvas canvas, FoliageLeaf leaf) {
    canvas.save();
    canvas.translate(leaf.x, leaf.y);
    canvas.rotate(leaf.degrees * math.pi / 180);
    canvas.scale(leaf.scale);
    canvas.drawPath(Foliage.leafLeft, Paint()..color = leaf.tone[0]);
    canvas.drawPath(Foliage.leafRight, Paint()..color = leaf.tone[1]);
    final vein = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Foliage.midrib,
      vein
        ..strokeWidth = 1.8
        ..color = AppColors.leafVeinMain,
    );
    canvas.drawPath(
      Foliage.veins,
      vein
        ..strokeWidth = 1.3
        ..color = AppColors.leafVeinSide,
    );
    canvas.restore();
  }

  /// `float`: 0%/100% at rest and .35 opacity, 50% at (8, -14) and full.
  static void _paintSeeds(Canvas canvas, double t) {
    for (final seed in Foliage.seeds) {
      final p = CssLoop.midpoint(t, seed.period, offset: seed.offset);
      final opacity = 0.35 + 0.65 * p;
      canvas.drawCircle(
        Offset(seed.x + 8 * p, seed.y - 14 * p),
        seed.radius,
        Paint()..color = seed.color.withValues(alpha: seed.color.a * opacity),
      );
    }
  }

  @override
  bool shouldRepaint(FoliagePainter oldDelegate) => oldDelegate.shiftY != shiftY;
}
