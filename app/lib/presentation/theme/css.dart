import 'dart:math' as math;

import 'package:flutter/rendering.dart';

/// Helpers that reproduce CSS semantics exactly, so values copied from the
/// prototype stylesheet render the same in Flutter.
abstract final class Css {
  /// CSS `box-shadow: x y blur spread color`.
  ///
  /// CSS blur is twice the Gaussian sigma; Flutter derives sigma from
  /// blurRadius as `r * 0.57735 + 0.5`. Passing the CSS number straight
  /// through makes every shadow about 20% softer than the prototype.
  static BoxShadow shadow(double x, double y, double blur, double spread, Color color) => BoxShadow(
    offset: Offset(x, y),
    blurRadius: math.max(0, (blur / 2 - 0.5) / 0.57735),
    spreadRadius: spread,
    color: color,
  );

  /// CSS `linear-gradient(<angle>deg, ...)`.
  ///
  /// CSS angles run clockwise from "to top", and the gradient line is long
  /// enough that the corners land exactly on 0% and 100%. Flutter's
  /// corner-to-corner alignment only matches that for square boxes.
  static LinearGradient linear(double degrees, List<Color> colors, [List<double>? stops]) =>
      LinearGradient(colors: colors, stops: stops, transform: _CssAngle(degrees));

  /// CSS `radial-gradient(circle, ...)` on a box: the default size is
  /// `farthest-corner`, so 100% sits at the corner, not at the edge.
  static RadialGradient radialCircle(List<Color> colors, List<double> stops) =>
      RadialGradient(colors: colors, stops: stops, radius: math.sqrt2 / 2);
}

/// Rotates and stretches a left-to-right gradient into a CSS angle gradient.
class _CssAngle extends GradientTransform {
  const _CssAngle(this.degrees);

  final double degrees;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final theta = degrees * math.pi / 180;
    final length = (bounds.width * math.sin(theta)).abs() + (bounds.height * math.cos(theta)).abs();
    final scale = bounds.width == 0 ? 1.0 : length / bounds.width;
    final center = bounds.center;
    return Matrix4.identity()
      ..translateByDouble(center.dx, center.dy, 0, 1)
      ..rotateZ(theta - math.pi / 2)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-center.dx, -center.dy, 0, 1);
  }
}
