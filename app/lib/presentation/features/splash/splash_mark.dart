import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/css.dart';
import 'logo_mark_painter.dart';
import 'splash_timeline_values.dart';

/// The 136 x 136 mark box: soft glow behind, logo (drawn at 118) in front.
class SplashMark extends StatelessWidget {
  const SplashMark({super.key, required this.values});

  final SplashTimelineValues values;

  static const box = 136.0;
  static const logoSize = 118.0;

  /// The glow circle extends 44 past the mark box on every side.
  static const glowOutset = 44.0;

  @override
  Widget build(BuildContext context) {
    final pop = values.markPop;
    return SizedBox.square(
      dimension: box,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            left: -glowOutset,
            top: -glowOutset,
            right: -glowOutset,
            bottom: -glowOutset,
            child: Opacity(
              opacity: values.glowOpacity,
              child: Transform.scale(
                scale: values.glowScale,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: Css.radialCircle(
                      [AppColors.splashGlowCore, AppColors.splashGlowMid, AppColors.splashGlowMid.withValues(alpha: 0)],
                      const [0, 0.38, 0.68],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Opacity(
            opacity: pop.clamp(0.0, 1.0),
            child: Transform.rotate(
              angle: -12 * math.pi / 180 * (1 - pop),
              child: Transform.scale(
                scale: 0.55 + 0.45 * pop,
                child: CustomPaint(size: const Size.square(logoSize), painter: LogoMarkPainter(values.logo)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
