import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/session.dart';
import '../../l10n/app_language.dart';
import '../../navigation/app_navigator.dart';
import '../../providers/session_controller.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import 'splash_background_painter.dart';
import 'splash_mark.dart';
import 'splash_timeline_values.dart';
import 'splash_wordmark.dart';

/// 3000 ms brand moment on one controller (handoff, "Splash"), then Sign in,
/// or Home if a user is stored. Tapping anywhere skips straight to leaving.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  /// The content column sits this far above true centre. CSS `margin-top:
  /// -34px` on a centred flex item moves it up by half the margin.
  static const raise = 17.0;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: SplashTimeline.total)
    ..forward().whenComplete(_leave);
  bool _leaving = false;

  Future<void> _leave() async {
    if (_leaving) return;
    _leaving = true;
    final session = await ref.read(sessionProvider.future);
    if (!mounted) return;
    if (session is SignedIn) {
      AppNavigator.fromSplashToHome(context);
    } else {
      AppNavigator.fromSplashToSignIn(context);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: context.l10n.appNameLatin,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _leave,
        child: ColoredBox(
          color: AppColors.splashLaunch,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final values = SplashTimelineValues(_controller.value, reduceMotion: reduceMotion);
              return Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(painter: SplashBackgroundPainter(values.reveal)),
                  Center(
                    child: Transform.translate(
                      offset: const Offset(0, -SplashScreen.raise),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SplashMark(values: values),
                          const SizedBox(height: 22),
                          SplashWordmark(values: values),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
