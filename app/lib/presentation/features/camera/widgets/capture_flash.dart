import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_motion.dart';

/// `.flash`: white over everything, opacity .9 -> 0 in 500 ms ease-out,
/// played each time [shots] goes up.
class CaptureFlash extends StatefulWidget {
  const CaptureFlash({super.key, required this.shots});

  final ValueListenable<int> shots;

  @override
  State<CaptureFlash> createState() => _CaptureFlashState();
}

class _CaptureFlashState extends State<CaptureFlash> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: AppDurations.captureFlash, value: 1);

  @override
  void initState() {
    super.initState();
    widget.shots.addListener(_fire);
  }

  void _fire() {
    if (!MediaQuery.disableAnimationsOf(context)) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    widget.shots.removeListener(_fire);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final opacity = 1 - Curves.easeOut.transform(_controller.value);
        if (opacity <= 0) return const SizedBox.expand();
        return ColoredBox(color: AppColors.captureFlash.withValues(alpha: AppColors.captureFlash.a * opacity));
      },
    ),
  );
}
