import 'package:flutter/widgets.dart';

import '../theme/app_motion.dart';

/// Every tappable scales to .965 while pressed, 220 ms ease, and back
/// (handoff, "Micro-interactions").
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.onTap, required this.child, this.semanticLabel, this.selected});

  /// Null disables the control: no press feedback, no tap.
  final VoidCallback? onTap;
  final Widget child;
  final String? semanticLabel;
  final bool? selected;

  static const pressedScale = 0.965;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value && mounted) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: enabled ? (_) => _setPressed(false) : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        child: AnimatedScale(
          scale: _pressed ? Pressable.pressedScale : 1,
          duration: reduceMotion ? Duration.zero : AppDurations.press,
          curve: AppCurves.ease,
          child: widget.child,
        ),
      ),
    );
  }
}
