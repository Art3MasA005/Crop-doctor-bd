import 'package:flutter/widgets.dart';

import '../../../motion/css_keyframes.dart';
import '../../../motion/loop_clock.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_motion.dart';

/// `.sk`: three 14 px bars in 180 width pulsing opacity 1 -> .35 -> 1 every
/// 900 ms, the second and third starting 150 and 300 ms later.
class SkeletonBars extends StatelessWidget {
  const SkeletonBars({super.key});

  static const _width = 180.0;
  static const _height = 14.0;
  static const _gap = 6.0;
  static const _delays = [0.0, 0.15, 0.3];
  static const _dim = 0.35;

  static double opacityAt(double seconds, double delay) {
    if (seconds < delay) return 1;
    final period = AppDurations.skeletonPulse.inMicroseconds / Duration.microsecondsPerSecond;
    return 1 - (1 - _dim) * CssLoop.midpoint(seconds - delay, period);
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: _width,
      child: LoopClock(
        builder: (context, seconds) => ValueListenableBuilder<double>(
          valueListenable: seconds,
          builder: (context, s, _) => Row(
            children: [
              for (var i = 0; i < _delays.length; i++) ...[
                if (i > 0) const SizedBox(width: _gap),
                Expanded(
                  child: Opacity(
                    opacity: opacityAt(s, _delays[i]),
                    child: const SizedBox(
                      height: _height,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.track,
                          borderRadius: BorderRadius.all(Radius.circular(_height / 2)),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
