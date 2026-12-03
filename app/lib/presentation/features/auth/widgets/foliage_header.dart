import 'package:flutter/widgets.dart';

import '../../../motion/css_keyframes.dart';
import '../../../motion/loop_clock.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_motion.dart';
import 'foliage_painter.dart';

/// The leafy header behind the auth screens: full width, fixed, fading to
/// transparent from 62% of its height. Enters with opacity 0 -> 1 and
/// translateY -24 -> 0 over 900 ms ease, then sways forever.
class FoliageHeader extends StatelessWidget {
  const FoliageHeader({super.key, this.short = false});

  /// Sign up uses a 200 high header with the drawing moved up 58.
  final bool short;

  static const height = 250.0;
  static const shortHeight = 200.0;
  static const shortShift = -58.0;
  static const _entranceMs = 900.0;
  static const _entranceRise = 24.0;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      child: SizedBox(
        height: short ? shortHeight : height,
        width: double.infinity,
        child: LoopClock(
          builder: (context, seconds) => ValueListenableBuilder<double>(
            valueListenable: seconds,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.white, AppColors.clearWhite],
                stops: [0.62, 1],
              ).createShader(bounds),
              child: CustomPaint(
                painter: FoliagePainter(seconds: seconds, shiftY: short ? shortShift : 0),
                size: Size.infinite,
              ),
            ),
            builder: (context, s, child) {
              final p = reduceMotion
                  ? 1.0
                  : cssOnce(s * 1000, delayMs: 0, durationMs: _entranceMs, curve: AppCurves.ease);
              return Opacity(
                opacity: p,
                child: Transform.translate(offset: Offset(0, -_entranceRise * (1 - p)), child: child),
              );
            },
          ),
        ),
      ),
    );
  }
}
