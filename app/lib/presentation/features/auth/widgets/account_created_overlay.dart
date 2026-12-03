import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../motion/css_keyframes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_motion.dart';
import '../../../theme/app_typography.dart';

/// Sign-up success: the screen frosts over (background at .75, blur 18,
/// 300 ms), a lime circle pops in (700 ms spring), and an ink check draws
/// itself after 350 ms (550 ms). The screen leaves for Home after 1500 ms.
class AccountCreatedOverlay extends StatefulWidget {
  const AccountCreatedOverlay({super.key});

  static const iconSize = 104.0;

  @override
  State<AccountCreatedOverlay> createState() => _AccountCreatedOverlayState();
}

class _AccountCreatedOverlayState extends State<AccountCreatedOverlay> with SingleTickerProviderStateMixin {
  static const _totalMs = 900.0;
  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      liveRegion: true,
      label: context.l10n.accountCreated,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final ms = reduceMotion ? _totalMs : _controller.value * _totalMs;
          final fade = cssOnce(ms, delayMs: 0, durationMs: 300);
          final pop = cssOnce(ms, delayMs: 0, durationMs: 700, curve: AppCurves.spring);
          final draw = cssOnce(ms, delayMs: 350, durationMs: 550);
          return Opacity(
            opacity: fade,
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: ColoredBox(
                color: AppColors.successScrim,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Opacity(
                        opacity: pop.clamp(0.0, 1.0),
                        child: Transform.rotate(
                          angle: -14 * math.pi / 180 * (1 - pop),
                          child: Transform.scale(
                            scale: 0.4 + 0.6 * pop,
                            child: CustomPaint(
                              size: const Size.square(AccountCreatedOverlay.iconSize),
                              painter: _CheckBadgePainter(draw: draw, started: ms > 350),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(context.l10n.accountCreated, style: AppType.sheetTitle(context.appLanguage)),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 104 viewBox: lime circle r48, check M32 53 l14 14 27-30, stroke 7.
class _CheckBadgePainter extends CustomPainter {
  const _CheckBadgePainter({required this.draw, required this.started});

  final double draw;
  final bool started;

  static final _check = Path()
    ..moveTo(32, 53)
    ..lineTo(46, 67)
    ..lineTo(73, 37);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / AccountCreatedOverlay.iconSize);
    canvas.drawCircle(const Offset(52, 52), 48, Paint()..color = AppColors.lime);
    if (!started || draw <= 0) return;
    final metric = _check.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * draw),
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckBadgePainter oldDelegate) => oldDelegate.draw != draw || oldDelegate.started != started;
}
