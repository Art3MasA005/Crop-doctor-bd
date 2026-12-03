import 'package:flutter/animation.dart';

import '../../theme/app_motion.dart';
import 'logo_mark_painter.dart';

/// Every splash layer's state at one point of the 3000 ms timeline.
///
/// Most layers are a single interval from [SplashTimeline]. The glow is not:
/// its CSS keyframes put opacity stops at 0/55/100% but transform stops only
/// at 0/100%, and CSS applies the timing function per keyframe segment, so
/// the two properties are eased separately here.
class SplashTimelineValues {
  SplashTimelineValues(double t, {required bool reduceMotion}) : _t = reduceMotion ? 1 : t;

  final double _t;

  double get _ms => _t * SplashTimeline.total.inMilliseconds;

  double get reveal => SplashTimeline.reveal.transform(_t);

  /// spPop: opacity 0 -> 1, scale .55 -> 1, rotate -12deg -> 0, pop curve.
  double get markPop => SplashTimeline.markPop.transform(_t);

  double get glowScale => 0.6 + 0.4 * AppCurves.soft.transform(_glowRaw);

  double get glowOpacity {
    final raw = _glowRaw;
    if (_ms <= _glowStartMs) return 0;
    if (raw < 0.55) return AppCurves.soft.transform(raw / 0.55);
    return 1 - 0.3 * AppCurves.soft.transform((raw - 0.55) / 0.45);
  }

  static const _glowStartMs = 800.0;
  static const _glowDurationMs = 1600.0;
  double get _glowRaw => ((_ms - _glowStartMs) / _glowDurationMs).clamp(0.0, 1.0);

  LogoMarkProgress get logo => LogoMarkProgress(
    stem: SplashTimeline.stem.transform(_t),
    stemVisible: _drawVisible(SplashTimeline.stem),
    leaf: SplashTimeline.leafGrow.transform(_t),
    check: SplashTimeline.check.transform(_t),
    checkVisible: _drawVisible(SplashTimeline.check),
    sheen: SplashTimeline.sheen.transform(_t),
  );

  /// `drawIn` keeps opacity 0 for the first 1% of the stroke animation;
  /// without this a round cap would show as a dot at the very first frame.
  bool _drawVisible(Interval stroke) => _t > stroke.begin + (stroke.end - stroke.begin) * 0.01;

  double character(int index) => SplashTimeline.character(index).transform(_t);

  double get subtitle => SplashTimeline.subtitle.transform(_t);
}
