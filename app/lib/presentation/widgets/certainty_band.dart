import 'package:flutter/widgets.dart';

import '../../domain/entities/certainty.dart';
import '../l10n/app_language.dart';
import '../l10n/labels.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

enum BandSize {
  /// 96 wide, 10 high, gap 4.
  regular(96, 10, 4),

  /// 132 wide, 14 high, gap 5.
  large(132, 14, 5),

  /// 60 wide, 8 high, gap 3.
  small(60, 8, 3);

  const BandSize(this.width, this.height, this.gap);
  final double width;
  final double height;
  final double gap;
}

/// Three-segment certainty band.
///
/// Takes a [Certainty], never a number: the app shows no raw percentage
/// outside Settings -> Model info. Fairly sure fills three ink
/// segments; Likely two and Not sure one, in caution. Always shown with its
/// words nearby; the band's own semantics carry them too.
///
/// Each filled segment grows from its left edge, 450 ms spring, starting
/// 350 + i x 70 ms after the band appears. Empty segments do not animate.
class CertaintyBand extends StatefulWidget {
  const CertaintyBand({super.key, required this.certainty, this.size = BandSize.regular});

  final Certainty certainty;
  final BandSize size;

  @override
  State<CertaintyBand> createState() => _CertaintyBandState();
}

class _CertaintyBandState extends State<CertaintyBand> with SingleTickerProviderStateMixin {
  static const _lastStartMs = 350 + 2 * 70;
  static final _totalMs = _lastStartMs + AppDurations.bandFill.inMilliseconds;

  late final _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _totalMs),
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

  double _fill(int i) {
    final startMs = AppDurations.bandDelay.inMilliseconds + i * AppDurations.bandStep.inMilliseconds;
    final t = ((_controller.value * _totalMs - startMs) / AppDurations.bandFill.inMilliseconds).clamp(0.0, 1.0);
    return AppCurves.spring.transform(t);
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final filled = widget.certainty.segments;
    final color = widget.certainty == Certainty.fairlySure ? AppColors.ink : AppColors.caution;
    final radius = BorderRadius.circular(size.height / 2);
    return Semantics(
      label: context.l10n.certainty(widget.certainty),
      excludeSemantics: true,
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) SizedBox(width: size.gap),
                Expanded(
                  child: i < filled
                      ? Transform.scale(
                          scaleX: _fill(i),
                          alignment: Alignment.centerLeft,
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: color, borderRadius: radius),
                          ),
                        )
                      : DecoratedBox(
                          decoration: BoxDecoration(color: AppColors.track, borderRadius: radius),
                        ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
