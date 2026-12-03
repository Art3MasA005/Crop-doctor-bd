import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_motion.dart';

/// Lets non-widget code ask the [ScreenCrossFade] widget to freeze the
/// current frame just before something changes the whole screen.
class ScreenCrossFadeController {
  _ScreenCrossFadeState? _host;

  /// Snapshot what is on screen now and fade it out over the next frames.
  /// Call immediately before the change (e.g. the locale switch).
  void captureOutgoingFrame() => _host?._capture();
}

final screenCrossFadeProvider = Provider((ref) => ScreenCrossFadeController());

/// Cross-fades the whole app from its previous look to its new one, 400 ms
/// ease, opacity only (handoff: language change uses the "fade" transition).
///
/// The prototype re-renders the screen for a language change. Here the old
/// frame is snapshotted and faded out above the live screen instead, so form
/// text, focus and scroll position survive the switch. With an opaque screen
/// underneath, "old fading out on top" composites exactly like a cross-fade.
class ScreenCrossFade extends ConsumerStatefulWidget {
  const ScreenCrossFade({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ScreenCrossFade> createState() => _ScreenCrossFadeState();
}

class _ScreenCrossFadeState extends ConsumerState<ScreenCrossFade> with SingleTickerProviderStateMixin {
  final _boundary = GlobalKey();
  late final _controller = AnimationController(vsync: this, duration: AppDurations.screenFade);
  late final _opacity = ReverseAnimation(CurvedAnimation(parent: _controller, curve: AppCurves.ease));
  ui.Image? _frame;
  late final ScreenCrossFadeController _registry;

  @override
  void initState() {
    super.initState();
    _registry = ref.read(screenCrossFadeProvider).._host = this;
  }

  void _capture() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    final boundary = _boundary.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null || !boundary.hasSize) return;
    final image = boundary.toImageSync(pixelRatio: MediaQuery.devicePixelRatioOf(context));
    _frame?.dispose();
    setState(() => _frame = image);
    _controller.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      setState(() {
        _frame?.dispose();
        _frame = null;
      });
    });
  }

  @override
  void dispose() {
    if (_registry._host == this) _registry._host = null;
    _controller.dispose();
    _frame?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frame = _frame;
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(key: _boundary, child: widget.child),
        if (frame != null)
          IgnorePointer(
            child: FadeTransition(
              opacity: _opacity,
              child: RawImage(image: frame, fit: BoxFit.fill),
            ),
          ),
      ],
    );
  }
}
