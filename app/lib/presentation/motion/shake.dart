import 'package:flutter/widgets.dart';

import '../theme/app_motion.dart';

/// Shakes [child] +-7 px whenever [trigger] changes (failed form submit).
///
/// CSS: keyframes 20%,60% -7px; 40%,80% +7px over 420 ms with `ease`, which
/// CSS applies to each of the five segments separately.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.trigger, required this.child});

  final int trigger;
  final Widget child;

  static const distance = 7.0;
  static const _stops = [0.0, -distance, distance, -distance, distance, 0.0];

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: AppDurations.fieldShake);

  @override
  void didUpdateWidget(Shake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger && !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  double _offset(double t) {
    if (t <= 0 || t >= 1) return 0;
    final segment = (t * 5).floor();
    final local = Curves.ease.transform(t * 5 - segment);
    final from = Shake._stops[segment];
    final to = Shake._stops[segment + 1];
    return from + (to - from) * local;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) => Transform.translate(offset: Offset(_offset(_controller.value), 0), child: child),
  );
}
