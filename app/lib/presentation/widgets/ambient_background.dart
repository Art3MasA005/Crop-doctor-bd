import 'package:flutter/widgets.dart';

import '../motion/css_keyframes.dart';
import '../motion/loop_clock.dart';
import '../theme/app_colors.dart';
import '../theme/css.dart';

/// Three blurred colour fields behind every app screen except Camera,
/// Splash and Auth. They drift slowly and never scroll with the content.
class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: LoopClock(
      builder: (context, seconds) => ValueListenableBuilder<double>(
        valueListenable: seconds,
        builder: (context, s, _) => Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // drift 14s alternate: translate(-60, 50) scale(1.12).
            _Blob(
              size: 360,
              right: -130,
              top: -70,
              color: AppColors.ambientLime,
              t: CssLoop.alternate(s, 14),
              dx: -60,
              dy: 50,
              scale: 1.12,
            ),
            // drift2 18s alternate: translate(70, -60) scale(1.08).
            _Blob(
              size: 400,
              left: -170,
              top: 320,
              color: AppColors.ambientMint,
              t: CssLoop.alternate(s, 18),
              dx: 70,
              dy: -60,
              scale: 1.08,
            ),
            // drift 16s alternate-reverse.
            _Blob(
              size: 340,
              right: -120,
              bottom: -60,
              color: AppColors.ambientSky,
              t: CssLoop.alternate(s, 16, reverse: true),
              dx: -60,
              dy: 50,
              scale: 1.12,
            ),
          ],
        ),
      ),
    ),
  );
}

class _Blob extends StatelessWidget {
  const _Blob({
    required this.size,
    required this.color,
    required this.t,
    required this.dx,
    required this.dy,
    required this.scale,
    this.left,
    this.right,
    this.top,
    this.bottom,
  });

  final double size;
  final Color color;
  final double t;
  final double dx;
  final double dy;
  final double scale;
  final double? left;
  final double? right;
  final double? top;
  final double? bottom;

  @override
  Widget build(BuildContext context) => Positioned(
    left: left,
    right: right,
    top: top,
    bottom: bottom,
    width: size,
    height: size,
    child: Transform.translate(
      offset: Offset(dx * t, dy * t),
      child: Transform.scale(
        scale: 1 + (scale - 1) * t,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: Css.radialCircle([color, color.withValues(alpha: 0)], const [0, 0.68]),
          ),
        ),
      ),
    ),
  );
}
