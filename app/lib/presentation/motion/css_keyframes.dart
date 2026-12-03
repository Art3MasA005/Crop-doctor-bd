import 'package:flutter/animation.dart';

import '../theme/app_motion.dart';

/// Evaluates the prototype's infinite CSS animations at a point in time.
///
/// Idle loops are driven by one clock (seconds since the widget appeared)
/// instead of an AnimationController each, so a painter with five swaying
/// groups repaints once per frame.
abstract final class CssLoop {
  /// `@keyframes x { 50% { <to> } }` with `ease-in-out`: 0 -> 1 -> 0 over
  /// [period], each half eased. A negative CSS delay starts the loop that far
  /// in, so it is passed as [offset].
  static double midpoint(double seconds, double period, {double offset = 0}) {
    final phase = _phase(seconds + offset, period);
    final half = phase < 0.5 ? phase * 2 : 2 - phase * 2;
    return AppCurves.sway.transform(half);
  }

  /// `animation: x <duration> ease-in-out infinite alternate`: 0 -> 1 over
  /// [duration], then 1 -> 0, eased both ways. `alternate-reverse` starts at 1.
  static double alternate(double seconds, double duration, {bool reverse = false, double offset = 0}) {
    final value = midpoint(seconds, duration * 2, offset: offset);
    return reverse ? 1 - value : value;
  }

  static double _phase(double seconds, double period) {
    final p = (seconds / period) % 1.0;
    return p < 0 ? p + 1 : p;
  }
}

/// Progress of a one-shot CSS animation with `fill-mode: both`: 0 before
/// [delay], 1 after it ends, [curve] in between.
double cssOnce(double elapsedMs, {required double delayMs, required double durationMs, Curve curve = AppCurves.ease}) {
  final t = ((elapsedMs - delayMs) / durationMs).clamp(0.0, 1.0);
  return curve.transform(t);
}
