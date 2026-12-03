import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../motion/entrance_stagger.dart';
import '../../../theme/app_motion.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/line_icon.dart';
import 'alternative_row.dart';
import 'result_pill.dart';

/// "Other possibilities": a pill that opens a list of alternatives.
///
/// Opening: height 0 -> auto 500 ms ease, opacity 0 -> 1 400 ms, the 10 px
/// gap above the list opens over 500 ms, the chevron turns 180 degrees with
/// a 450 ms spring, and the rows stagger in again.
class OtherPossibilities extends StatefulWidget {
  const OtherPossibilities({super.key, required this.alternatives, required this.open, required this.onToggle});

  final List<String> alternatives;
  final bool open;
  final VoidCallback onToggle;

  /// The pills column's gap; closed, the list pulls up by this much.
  static const _gap = 10.0;
  static const _rowGap = 8.0;

  @override
  State<OtherPossibilities> createState() => _OtherPossibilitiesState();
}

class _OtherPossibilitiesState extends State<OtherPossibilities> with TickerProviderStateMixin {
  late final _size = AnimationController(vsync: this, duration: AppDurations.collapse, value: widget.open ? 1 : 0);
  late final _chevron = AnimationController(vsync: this, duration: AppDurations.chevron, value: widget.open ? 1 : 0);
  int _opened = 0;

  @override
  void didUpdateWidget(OtherPossibilities oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.open == widget.open) return;
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (widget.open) {
      _opened++;
      reduce ? _size.value = 1 : _size.forward();
      reduce ? _chevron.value = 1 : _chevron.forward();
    } else {
      reduce ? _size.value = 0 : _size.reverse();
      reduce ? _chevron.value = 0 : _chevron.reverse();
    }
  }

  @override
  void dispose() {
    _size.dispose();
    _chevron.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: widget.open,
          child: ResultPill(
            icon: LineGlyph.list,
            iconSize: 24,
            iconStroke: 2.2,
            onTap: widget.onToggle,
            semanticLabel: l10n.otherPossibilities,
            trailing: AnimatedBuilder(
              animation: _chevron,
              builder: (context, child) =>
                  Transform.rotate(angle: math.pi * AppCurves.spring.transform(_chevron.value), child: child),
              child: const LineIcon(LineGlyph.chevronDown),
            ),
            child: Text(l10n.otherPossibilities, style: AppType.pillValue(context.appLanguage)),
          ),
        ),
        AnimatedBuilder(
          animation: _size,
          builder: (context, child) {
            final t = AppCurves.ease.transform(_size.value);
            // Opacity runs 400 of the 500 ms.
            final fade = AppCurves.ease.transform((_size.value * 1.25).clamp(0.0, 1.0));
            if (_size.value == 0) return const SizedBox.shrink();
            return Padding(
              padding: EdgeInsets.only(top: OtherPossibilities._gap * t),
              child: ClipRect(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: t,
                  child: Opacity(opacity: fade, child: child),
                ),
              ),
            );
          },
          child: EntranceStagger(
            key: ValueKey(_opened),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < widget.alternatives.length; i++) ...[
                  if (i > 0) const SizedBox(height: OtherPossibilities._rowGap),
                  StaggerItem(
                    index: i,
                    child: AlternativeRow(classId: widget.alternatives[i]),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
