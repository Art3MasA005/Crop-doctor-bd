import 'package:flutter/widgets.dart';

import '../../l10n/app_language.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_layout.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_surfaces.dart';
import '../../theme/app_typography.dart';
import '../line_icon.dart';
import '../surface.dart';
import 'toast_controller.dart';

/// Glass pill: enters from 150% above with the spring (550 ms), holds until
/// 2600 ms, then leaves upward (350 ms ease).
class ToastView extends StatefulWidget {
  const ToastView({super.key, required this.message, required this.onDone});

  final ToastMessage message;
  final VoidCallback onDone;

  static final Duration lifetime = AppDurations.toastHold + AppDurations.toastOut + const Duration(milliseconds: 50);

  @override
  State<ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<ToastView> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: ToastView.lifetime)
    ..forward().whenComplete(() {
      if (mounted) widget.onDone();
    });

  /// 0 = hidden above, 1 = resting.
  double _presence(double ms, bool reduceMotion) {
    if (reduceMotion) return 1;
    final inMs = AppDurations.toastIn.inMilliseconds;
    final holdMs = AppDurations.toastHold.inMilliseconds;
    final outMs = AppDurations.toastOut.inMilliseconds;
    if (ms < inMs) return AppCurves.spring.transform(ms / inMs);
    if (ms < holdMs) return 1;
    return 1 - AppCurves.ease.transform(((ms - holdMs) / outMs).clamp(0.0, 1.0));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.appLanguage;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final pill = Surface(
      recipe: AppSurfaces.glass,
      borderRadius: BorderRadius.circular(AppRadius.toast),
      padding: const EdgeInsets.fromLTRB(8, 8, 18, 8),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSize.toastMinHeight - 16 - 2 * Surface.inset(AppSurfaces.glass)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppSize.toastIcon,
              height: AppSize.toastIcon,
              decoration: const BoxDecoration(color: AppColors.lime, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: LineIcon(
                widget.message.icon == ToastIcon.check ? LineGlyph.check : LineGlyph.info,
                size: 20,
                strokeWidth: 2.4,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(child: Text(widget.message.text, style: AppType.toast(lang))),
          ],
        ),
      ),
    );
    return Semantics(
      liveRegion: true,
      child: AnimatedBuilder(
        animation: _controller,
        child: pill,
        builder: (context, child) {
          final p = _presence(_controller.value * ToastView.lifetime.inMilliseconds, reduceMotion);
          return Opacity(
            opacity: p.clamp(0.0, 1.0),
            child: FractionalTranslation(translation: Offset(0, -1.5 * (1 - p)), child: child),
          );
        },
      ),
    );
  }
}
