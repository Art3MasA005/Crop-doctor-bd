import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../motion/css_keyframes.dart';
import '../../../motion/loop_clock.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_motion.dart';

/// Grass along the bottom of the auth screens: 110 high, fading upward to
/// 70%. Fades in over 1 s after 300 ms; each blade sways +3deg about its base
/// every 5 s, the blades 0.7 s apart.
class GrassFooter extends StatelessWidget {
  const GrassFooter({super.key});

  static const height = 110.0;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: LoopClock(
          builder: (context, seconds) => ValueListenableBuilder<double>(
            valueListenable: seconds,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.clearWhite, AppColors.white],
                stops: [0, 0.7],
              ).createShader(bounds),
              child: CustomPaint(painter: _GrassPainter(seconds), size: Size.infinite),
            ),
            builder: (context, s, child) => Opacity(
              opacity: reduceMotion ? 1 : cssOnce(s * 1000, delayMs: 300, durationMs: 1000, curve: AppCurves.ease),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _Blade {
  const _Blade(this.x, this.degrees, this.scale, this.color);
  final double x;
  final double degrees;
  final double scale;
  final Color color;
}

/// Fitted like SVG `xMidYMax slice` in a 390 x 110 viewBox.
class _GrassPainter extends CustomPainter {
  _GrassPainter(this.seconds) : super(repaint: seconds);

  final ValueListenable<double> seconds;

  static const _viewBox = Size(390, 110);
  static const _swayDegrees = 3.0;
  static const _period = 5.0;
  static const _stagger = 0.7;

  static const _blades = [
    _Blade(8, -8, 0.62, AppColors.grassA),
    _Blade(26, 6, 0.8, AppColors.grassB),
    _Blade(44, -4, 0.55, AppColors.grassC),
    _Blade(70, 10, 0.7, AppColors.grassD),
    _Blade(96, -10, 0.5, AppColors.grassC),
    _Blade(300, 8, 0.6, AppColors.grassC),
    _Blade(322, -6, 0.78, AppColors.grassB),
    _Blade(344, 4, 0.56, AppColors.grassA),
    _Blade(366, -12, 0.72, AppColors.grassD),
    _Blade(384, 6, 0.5, AppColors.grassC),
  ];

  /// `#bl`: a tapering blade, base at (0, 0), tip at (2, -140).
  static final _bladePath = Path()
    ..moveTo(0, 0)
    ..cubicTo(-5, -40, -4, -90, 2, -140)
    ..cubicTo(6, -90, 7, -40, 0, 0)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.max(size.width / _viewBox.width, size.height / _viewBox.height);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate((size.width - _viewBox.width * scale) / 2, size.height - _viewBox.height * scale);
    canvas.scale(scale);
    for (var i = 0; i < _blades.length; i++) {
      final blade = _blades[i];
      final sway = _swayDegrees * CssLoop.midpoint(seconds.value, _period, offset: i * _stagger);
      canvas.save();
      canvas.translate(blade.x, _viewBox.height);
      canvas.rotate(sway * math.pi / 180);
      canvas.translate(0, 2);
      canvas.rotate(blade.degrees * math.pi / 180);
      canvas.scale(blade.scale);
      canvas.drawPath(_bladePath, Paint()..color = blade.color);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GrassPainter oldDelegate) => false;
}
