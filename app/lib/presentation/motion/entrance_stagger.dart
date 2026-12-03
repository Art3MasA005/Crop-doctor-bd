import 'package:flutter/widgets.dart';

import '../theme/app_motion.dart';

/// Plays the screen-entrance stagger for every [StaggerItem] below it.
///
/// Handoff, "Entrance stagger": each direct child of a screen's main column
/// fades in and rises 18 px over 620 ms, starting at 90 + min(i, 10) x 55 ms.
/// It replays whenever the screen becomes current again, as the prototype
/// re-renders a screen each time it is shown, but not for in-place changes.
class EntranceStagger extends StatefulWidget {
  const EntranceStagger({super.key, required this.child});

  final Widget child;

  static final Duration total =
      AppDurations.staggerBase + AppDurations.staggerStep * AppDurations.staggerMaxIndex + AppDurations.staggerItem;

  @override
  State<EntranceStagger> createState() => _EntranceStaggerState();
}

class _EntranceStaggerState extends State<EntranceStagger> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: EntranceStagger.total);
  Animation<double>? _routeAbove;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
    final above = ModalRoute.of(context)?.secondaryAnimation;
    if (above != _routeAbove) {
      _routeAbove?.removeStatusListener(_onRouteAboveStatus);
      _routeAbove = above?..addStatusListener(_onRouteAboveStatus);
    }
  }

  /// The route above starts popping: this screen is being shown again.
  void _onRouteAboveStatus(AnimationStatus status) {
    if (status == AnimationStatus.reverse && !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _routeAbove?.removeStatusListener(_onRouteAboveStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _StaggerScope(animation: _controller, child: widget.child);
}

class _StaggerScope extends InheritedWidget {
  const _StaggerScope({required this.animation, required super.child});

  final Animation<double> animation;

  @override
  bool updateShouldNotify(_StaggerScope oldWidget) => oldWidget.animation != animation;
}

/// One staggered child. [index] is its position in the screen's column; list
/// rows continue the count from their container's position.
class StaggerItem extends StatelessWidget {
  const StaggerItem({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  static const rise = 18.0;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_StaggerScope>();
    if (scope == null) return child;
    final totalMs = EntranceStagger.total.inMicroseconds / 1000;
    final startMs =
        (AppDurations.staggerBase + AppDurations.staggerStep * index.clamp(0, AppDurations.staggerMaxIndex))
            .inMicroseconds /
        1000;
    final endMs = startMs + AppDurations.staggerItem.inMicroseconds / 1000;
    final t = CurvedAnimation(
      parent: scope.animation,
      curve: Interval(startMs / totalMs, endMs / totalMs, curve: AppCurves.ease),
    );
    return AnimatedBuilder(
      animation: t,
      child: child,
      builder: (context, child) => Opacity(
        opacity: t.value,
        child: Transform.translate(offset: Offset(0, rise * (1 - t.value)), child: child),
      ),
    );
  }
}
