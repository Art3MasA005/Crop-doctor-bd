import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../theme/app_motion.dart';
import '../theme/app_surfaces.dart';

/// The handoff's confirm-sheet recipe as a route: ink scrim at .32 fading in
/// over 250 ms, a white .88 blurred sheet rising from below with the spring
/// over 600 ms. Tapping the scrim closes it.
class BottomSheetRoute<T> extends PopupRoute<T> {
  BottomSheetRoute({required this.builder, required this.dismissLabel});

  final WidgetBuilder builder;
  final String dismissLabel;

  static const _rise = Duration(milliseconds: 600);
  static const _scrimFadeMs = 250;

  @override
  Duration get transitionDuration => _rise;

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: _scrimFadeMs);

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => dismissLabel;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final scrim = reduceMotion
        ? kAlwaysCompleteAnimation
        : CurvedAnimation(
            parent: animation,
            curve: Interval(0, _scrimFadeMs / _rise.inMilliseconds, curve: AppCurves.ease),
          );
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: FadeTransition(
              opacity: scrim,
              child: const ColoredBox(color: AppColors.sheetScrim),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: AnimatedBuilder(
            animation: animation,
            builder: (context, child) {
              final closing = animation.status == AnimationStatus.reverse;
              final t = reduceMotion ? 1.0 : (closing ? animation.value : AppCurves.spring.transform(animation.value));
              return closing
                  ? Opacity(opacity: t, child: child)
                  : FractionalTranslation(translation: Offset(0, 1 - t), child: child);
            },
            child: _SheetSurface(child: builder(context)),
          ),
        ),
      ],
    );
  }
}

class _SheetSurface extends StatelessWidget {
  const _SheetSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.vertical(top: Radius.circular(AppRadius.sheet));
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: AppSurfaces.backdrop(sigma: 30, saturation: 1.8),
        child: Container(
          width: double.infinity,
          color: AppColors.confirmSheet,
          padding: EdgeInsets.fromLTRB(20, 24, 20, 24 + MediaQuery.paddingOf(context).bottom),
          child: child,
        ),
      ),
    );
  }
}
