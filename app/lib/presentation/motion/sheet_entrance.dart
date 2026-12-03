import 'package:flutter/widgets.dart';

import '../theme/app_motion.dart';

enum SheetEntranceKind {
  /// `rise`: from fully below its place, 700 ms spring (controls, error and
  /// result sheets).
  rise,

  /// `inFade`: opacity 0 -> 1, 300 ms ease (the Analysing sheet).
  fade,
}

/// Plays a sheet's entrance once, when it first appears. Give each sheet its
/// own key so a new mode plays its own entrance.
class SheetEntrance extends StatefulWidget {
  const SheetEntrance({super.key, required this.kind, required this.child});

  final SheetEntranceKind kind;
  final Widget child;

  static const fadeDuration = Duration(milliseconds: 300);

  @override
  State<SheetEntrance> createState() => _SheetEntranceState();
}

class _SheetEntranceState extends State<SheetEntrance> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.kind == SheetEntranceKind.rise ? AppDurations.sheetRise : SheetEntrance.fadeDuration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => switch (widget.kind) {
    SheetEntranceKind.rise => AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => FractionalTranslation(
        translation: Offset(0, 1 - AppCurves.spring.transform(_controller.value)),
        child: child,
      ),
    ),
    SheetEntranceKind.fade => FadeTransition(
      opacity: CurvedAnimation(parent: _controller, curve: AppCurves.ease),
      child: widget.child,
    ),
  };
}
