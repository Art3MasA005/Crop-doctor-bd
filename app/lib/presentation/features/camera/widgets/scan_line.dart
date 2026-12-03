import 'package:flutter/widgets.dart';

import '../../../motion/loop_clock.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_motion.dart';

/// `.scanline`: a 4 px lime bar with a 1 px ink .55 outline, 36 px wider than
/// the brackets on each side, sweeping from 2% to 96% of their height and
/// back, 900 ms each way, linear (`scan .9s linear infinite alternate`).
///
/// Sized by its parent, the brackets' 290 x 290 box.
class ScanLine extends StatelessWidget {
  const ScanLine({super.key});

  static const _overhang = 36.0;
  static const _height = 4.0;
  static const _from = 0.02;
  static const _to = 0.96;

  /// Position in the sweep, 0 = top, 1 = bottom.
  static double sweep(double seconds) {
    final leg = AppDurations.scanSweep.inMicroseconds / Duration.microsecondsPerSecond;
    final t = (seconds / leg) % 2;
    return t <= 1 ? t : 2 - t;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => LoopClock(
      builder: (context, seconds) => ValueListenableBuilder<double>(
        valueListenable: seconds,
        builder: (context, s, _) {
          // Reduced motion: the clock rests at 0; show the line mid-frame
          // (CSS `top: 50%`) rather than pinned to the top edge.
          final reduce = MediaQuery.disableAnimationsOf(context);
          final fraction = reduce ? 0.5 : _from + (_to - _from) * sweep(s);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -_overhang,
                right: -_overhang,
                top: box.maxHeight * fraction,
                height: _height,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.lime,
                    borderRadius: BorderRadius.all(Radius.circular(2)),
                    // box-shadow: 0 0 0 1px: a 1 px ring outside the bar.
                    boxShadow: [BoxShadow(color: AppColors.scanLineOutline, spreadRadius: 1)],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}
