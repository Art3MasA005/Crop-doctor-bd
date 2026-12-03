import 'package:flutter/rendering.dart';

import '../../theme/app_colors.dart';
import '../../theme/css.dart';

/// The splash's lime field, fading in over the flat launch colour.
///
/// The app opens on [AppColors.splashLaunch], the same flat colour as the
/// Android launch window, so the system-to-app handover cannot be seen; the
/// gradient then settles in over it. Fill:
/// `radial-gradient(120% 70% at 50% 30%, #ECFB9C 0, transparent 62%)` over
/// `linear-gradient(170deg, #DCF353, #C3DF2F)`.
class SplashBackgroundPainter extends CustomPainter {
  const SplashBackgroundPainter(this.reveal);

  /// 0 = flat launch colour only, 1 = full gradient.
  final double reveal;

  @override
  void paint(Canvas canvas, Size size) {
    if (reveal <= 0) return;
    final rect = Offset.zero & size;
    canvas.saveLayer(rect, Paint()..color = AppColors.white.withValues(alpha: reveal.clamp(0.0, 1.0)));
    canvas.drawRect(
      rect,
      Paint()..shader = Css.linear(170, const [AppColors.splashLimeTop, AppColors.splashLimeBottom]).createShader(rect),
    );
    _paintHighlight(canvas, size);
    canvas.restore();
  }

  /// An ellipse 120% wide and 70% tall around (50%, 30%): a unit circle
  /// gradient stretched by those radii.
  void _paintHighlight(Canvas canvas, Size size) {
    final rx = size.width * 1.2;
    final ry = size.height * 0.7;
    canvas.save();
    canvas.translate(size.width * 0.5, size.height * 0.3);
    canvas.scale(rx, ry);
    const unit = Rect.fromLTRB(-1, -1, 1, 1);
    canvas.drawRect(
      Rect.fromLTRB(-0.5 / 1.2, -0.3 / 0.7, 0.5 / 1.2, 0.7 / 0.7),
      Paint()
        ..shader = RadialGradient(
          colors: [AppColors.splashHighlight, AppColors.splashHighlight.withValues(alpha: 0)],
          stops: const [0, 0.62],
        ).createShader(unit),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(SplashBackgroundPainter oldDelegate) => oldDelegate.reveal != reveal;
}
