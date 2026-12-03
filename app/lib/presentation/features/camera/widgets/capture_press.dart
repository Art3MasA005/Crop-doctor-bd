import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../theme/app_motion.dart';

/// `@keyframes press { 50% { scale(.96) } }`, 160 ms ease-out: the picture
/// presses in and back each time a photo is taken.
class CapturePress extends StatefulWidget {
  const CapturePress({super.key, required this.shots, required this.child});

  final ValueListenable<int> shots;
  final Widget child;

  static const _scale = 0.96;

  @override
  State<CapturePress> createState() => _CapturePressState();
}

class _CapturePressState extends State<CapturePress> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: AppDurations.shutterPress, value: 1);

  @override
  void initState() {
    super.initState();
    widget.shots.addListener(_press);
  }

  void _press() {
    if (!MediaQuery.disableAnimationsOf(context)) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    widget.shots.removeListener(_press);
    _controller.dispose();
    super.dispose();
  }

  /// Two keyframe segments, each eased out (CSS applies the timing function
  /// per segment).
  static double _depth(double t) => t < 0.5 ? Curves.easeOut.transform(t * 2) : 1 - Curves.easeOut.transform(t * 2 - 1);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) =>
        Transform.scale(scale: 1 - (1 - CapturePress._scale) * _depth(_controller.value), child: child),
  );
}
