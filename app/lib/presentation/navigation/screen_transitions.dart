import 'package:flutter/widgets.dart';

import '../theme/app_motion.dart';
import 'app_route.dart';

/// The prototype's in-/out- keyframes as Flutter transitions.
///
/// Each kind runs forwards on push. On pop Flutter reverses the controller;
/// the flipped curve makes the reversed motion still start fast and settle
/// slowly, as the CSS back animations do.
abstract final class ScreenTransitions {
  static Animation<double> _eased(Animation<double> parent, [Curve curve = AppCurves.ease]) =>
      _DirectionalCurve(parent, curve);

  static Widget enter(ScreenTransition kind, Animation<double> a, Widget child) => switch (kind) {
    ScreenTransition.none => child,
    // inFade .6s, delayed .15s, inside a 750 ms route.
    ScreenTransition.splash => FadeTransition(
      opacity: _eased(a, const Interval(0.2, 1, curve: AppCurves.ease)),
      child: child,
    ),
    // inFwd: translateX(40%) -> 0, opacity 0 -> 1.
    ScreenTransition.forward => _slide(_eased(a), const Offset(0.4, 0), Offset.zero, 0, 1, child),
    // inUp: translateY(14%) scale(.97) -> none, opacity 0 -> 1. Popping is
    // outDown, which is not inUp reversed: translateY(16%), no scale.
    // One widget structure for both directions, so the screen's state is
    // never remounted when the pop starts.
    ScreenTransition.up => AnimatedBuilder(
      animation: a,
      child: child,
      builder: (context, child) {
        final down = a.status == AnimationStatus.reverse;
        final t = _eased(a).value;
        return Opacity(
          opacity: t,
          child: FractionalTranslation(
            translation: Offset(0, (down ? 0.16 : 0.14) * (1 - t)),
            child: Transform.scale(scale: down ? 1 : 0.97 + 0.03 * t, child: child),
          ),
        );
      },
    ),
    ScreenTransition.fade => FadeTransition(opacity: _eased(a), child: child),
  };

  static Widget exit(ScreenTransition kind, Animation<double> s, Widget child) {
    final builder = _exits[kind];
    return builder == null ? child : builder(s, child);
  }

  static final Map<ScreenTransition, Widget Function(Animation<double>, Widget)> _exits = {
    // outSplash .55s: opacity -> 0, scale -> 1.05.
    ScreenTransition.splash: (s, child) {
      final t = _eased(s, const Interval(0, 550 / 750, curve: AppCurves.ease));
      return FadeTransition(
        opacity: ReverseAnimation(t),
        child: ScaleTransition(scale: Tween(begin: 1.0, end: 1.05).animate(t), child: child),
      );
    },
    // outFwd: translateX(-20%), opacity -> 0.
    ScreenTransition.forward: (s, child) => _slide(_eased(s), Offset.zero, const Offset(-0.2, 0), 1, 0, child),
    // outUp: scale(.94), opacity -> 0.
    ScreenTransition.up: (s, child) {
      final t = _eased(s);
      return FadeTransition(
        opacity: ReverseAnimation(t),
        child: ScaleTransition(scale: Tween(begin: 1.0, end: 0.94).animate(t), child: child),
      );
    },
    ScreenTransition.fade: (s, child) => FadeTransition(opacity: ReverseAnimation(_eased(s)), child: child),
  };

  static final Map<ScreenTransition, DelegatedTransitionBuilder> _delegates = {
    for (final entry in _exits.entries)
      entry.key: (context, animation, secondary, allowSnapshotting, child) =>
          MediaQuery.disableAnimationsOf(context) ? child : entry.value(secondary, child!),
  };

  static DelegatedTransitionBuilder? delegateFor(ScreenTransition kind) => _delegates[kind];

  static Widget _slide(
    Animation<double> t,
    Offset from,
    Offset to,
    double fromOpacity,
    double toOpacity,
    Widget child,
  ) => FadeTransition(
    opacity: Tween(begin: fromOpacity, end: toOpacity).animate(t),
    child: SlideTransition(
      position: Tween(begin: from, end: to).animate(t),
      child: child,
    ),
  );
}

/// [curve] while running forwards, `curve.flipped` while reversing.
///
/// Same result as `CurvedAnimation(reverseCurve: curve.flipped)` without the
/// status listener CurvedAnimation registers on its parent, which would leak
/// one listener every time a route rebuilds its transitions.
class _DirectionalCurve extends Animation<double> with AnimationWithParentMixin<double> {
  _DirectionalCurve(this.parent, this.curve);

  @override
  final Animation<double> parent;
  final Curve curve;

  @override
  double get value {
    final t = parent.value;
    return parent.status == AnimationStatus.reverse ? curve.flipped.transform(t) : curve.transform(t);
  }
}
