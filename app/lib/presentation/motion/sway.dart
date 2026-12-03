import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'css_keyframes.dart';
import 'loop_clock.dart';

/// `@keyframes sway { 50% { rotate(2.2deg) translateY(-5px) } }`: the leaf
/// cut-outs on Home cards breathe about their base.
class Sway extends StatelessWidget {
  const Sway({super.key, required this.period, required this.origin, required this.child, this.offset = 0});

  /// Seconds per full cycle (7 on the hero, 8 on tiles).
  final double period;

  /// CSS transform-origin as an alignment (55% 100% on the hero).
  final Alignment origin;

  /// Seconds already elapsed at start (a negative CSS delay).
  final double offset;
  final Widget child;

  static const degrees = 2.2;
  static const lift = 5.0;

  @override
  Widget build(BuildContext context) => LoopClock(
    builder: (context, seconds) => ValueListenableBuilder<double>(
      valueListenable: seconds,
      child: child,
      builder: (context, s, child) {
        final p = CssLoop.midpoint(s, period, offset: offset);
        return Transform.rotate(
          alignment: origin,
          angle: degrees * math.pi / 180 * p,
          child: Transform.translate(offset: Offset(0, -lift * p), child: child),
        );
      },
    ),
  );
}
