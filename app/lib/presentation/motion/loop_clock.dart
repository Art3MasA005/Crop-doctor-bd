import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Seconds since this widget appeared, ticking every frame.
///
/// Feeds the idle loops (foliage, grass, ambient blobs, swaying cut-outs).
/// With reduced motion the clock never starts, so every loop rests at its
/// first frame (handoff: "every animation and loop is off").
class LoopClock extends StatefulWidget {
  const LoopClock({super.key, required this.builder});

  final Widget Function(BuildContext context, ValueListenable<double> seconds) builder;

  @override
  State<LoopClock> createState() => _LoopClockState();
}

class _LoopClockState extends State<LoopClock> with SingleTickerProviderStateMixin {
  final _seconds = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(
    (elapsed) => _seconds.value = elapsed.inMicroseconds / Duration.microsecondsPerSecond,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce && _ticker.isActive) {
      _ticker.stop();
      _seconds.value = 0;
    } else if (!reduce && !_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _seconds);
}
