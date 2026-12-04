import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/attention_providers.dart';
import '../../../theme/app_motion.dart';
import 'attention_painter.dart';

/// The Grad-CAM spotlight over the result photo. Fades in once the map is
/// ready and out when the toggle goes off; the map stays cached meanwhile.
///
/// Decorative to a screen reader: [AttentionControls] says what it shows.
class AttentionOverlay extends ConsumerWidget {
  const AttentionOverlay({super.key, required this.request, required this.visible});

  final AttentionRequest request;
  final bool visible;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final map = ref.watch(attentionMapProvider(request)).valueOrNull;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: visible && map != null ? 1 : 0,
          duration: reduce ? Duration.zero : AppDurations.fade,
          child: map == null ? const SizedBox.expand() : CustomPaint(painter: AttentionPainter(map: map), size: Size.infinite),
        ),
      ),
    );
  }
}
