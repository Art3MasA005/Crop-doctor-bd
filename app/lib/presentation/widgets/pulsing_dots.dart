import 'package:flutter/widgets.dart';

import '../motion/css_keyframes.dart';
import '../motion/loop_clock.dart';

/// Submitting state of a button: three 8 px dots, each pulsing opacity
/// 1 -> .35 -> 1 every 900 ms, offset 0 / 150 / 300 ms.
class PulsingDots extends StatelessWidget {
  const PulsingDots({super.key, required this.color});

  final Color color;

  static const _size = 8.0;
  static const _gap = 6.0;
  static const _period = 0.9;
  static const _step = 0.15;

  @override
  Widget build(BuildContext context) => LoopClock(
    builder: (context, seconds) => ValueListenableBuilder<double>(
      valueListenable: seconds,
      builder: (context, s, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: _gap),
            Opacity(
              // A positive CSS delay holds the dot at its first frame
              // (full opacity) until its turn.
              opacity: s < i * _step ? 1 : 1 - 0.65 * CssLoop.midpoint(s - i * _step, _period),
              child: Container(
                width: _size,
                height: _size,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
