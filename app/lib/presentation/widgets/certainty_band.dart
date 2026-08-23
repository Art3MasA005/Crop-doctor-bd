import 'package:flutter/material.dart';

import '../../domain/entities/certainty.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

/// The three-segment band from docs/DESIGN.md §3 -- the app's visual grammar
/// for trust, shown on the result screen, every history row, and the disease
/// detail header.
///
/// It takes a [Certainty], never a double. That is deliberate: a percentage
/// implies a precision the model does not have, and the raw number appears in
/// exactly one place in the whole app (Settings -> Model info).
class CertaintyBand extends StatelessWidget {
  const CertaintyBand({
    super.key,
    required this.certainty,
    this.showLabel = true,
    this.height = 12,
  });

  final Certainty certainty;
  final bool showLabel;
  final double height;

  Color get _fill => switch (certainty) {
        Certainty.notSure => AppColors.inkSoft,
        Certainty.likely => AppColors.caution,
        Certainty.fairlySure => AppColors.healthy,
      };

  @override
  Widget build(BuildContext context) {
    final band = Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          Expanded(
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: i < certainty.segments ? _fill : AppColors.line,
                borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(i == 0 ? height / 2 : 0),
                  right: Radius.circular(i == 2 ? height / 2 : 0),
                ),
              ),
            ),
          ),
          if (i < 2) const SizedBox(width: 3),
        ],
      ],
    );

    if (!showLabel) return band;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        band,
        const SizedBox(height: AppSpace.base * 2),
        // Bangla first: this app is Bangla-first, English is the toggle.
        Text(
          certainty.bn,
          style: AppType.label.copyWith(color: _fill),
          // Semantics carry the meaning, not the colour -- the band must stay
          // readable for a colour-blind user in bright sun.
          semanticsLabel: '${certainty.bn}. ${certainty.en}',
        ),
      ],
    );
  }
}
