import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../../../domain/entities/attention_map.dart';
import '../../../theme/app_colors.dart';

/// Grad-CAM drawn as a spotlight: the parts the model leaned on stay as
/// photographed, the rest goes dark.
///
/// Not a rainbow heatmap. Red-to-blue over a leaf reads as "the red part is
/// diseased" -- for a healthy-leaf result too -- and washes out in sun. Dimming
/// keeps the leaf's own colours, which is what the farmer checks against.
class AttentionPainter extends CustomPainter {
  const AttentionPainter({required this.map});

  final AttentionMap map;

  /// Darkness where the model did not look at all.
  static const maxDim = 0.62;

  /// Screen cells per model cell: enough for a smooth ramp, few enough that
  /// a frame costs nothing (7 x 7 x 4 x 4 = 784 rects).
  static const subdivision = 4;

  static double dimFor(double attention) => maxDim * (1 - attention.clamp(0.0, 1.0));

  /// The model saw the whole photo stretched to a square; the screen shows
  /// it with BoxFit.cover. Lay the map over the photo's own rect, which
  /// overflows [size] on one axis.
  ///
  /// Not `applyBoxFit(...).destination`: for cover that is the visible box,
  /// with the crop expressed on the source side.
  static Rect photoRect(Size size, int photoWidth, int photoHeight) {
    final scale = math.max(size.width / photoWidth, size.height / photoHeight);
    return Alignment.center.inscribe(Size(photoWidth * scale, photoHeight * scale), Offset.zero & size);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (map.isFlat) return;
    final rect = photoRect(size, map.photoWidth, map.photoHeight);
    final nx = map.columns * subdivision, ny = map.rows * subdivision;
    final w = rect.width / nx, h = rect.height / ny;
    // No anti-aliasing: neighbouring cells must meet without hairline seams.
    final paint = Paint()..isAntiAlias = false;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var j = 0; j < ny; j++) {
      for (var i = 0; i < nx; i++) {
        final dim = dimFor(map.sample((i + 0.5) / nx, (j + 0.5) / ny));
        paint.color = AppColors.darkBottom.withValues(alpha: dim);
        canvas.drawRect(Rect.fromLTRB(rect.left + i * w, rect.top + j * h, rect.left + (i + 1) * w, rect.top + (j + 1) * h), paint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(AttentionPainter old) => !identical(old.map, map);
}
