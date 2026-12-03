import 'package:flutter/widgets.dart';

import '../../../../domain/entities/certainty.dart';
import '../../../l10n/app_language.dart';
import '../../../l10n/labels.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/certainty_band.dart';
import '../../../widgets/line_icon.dart';
import 'result_pill.dart';

/// The Certainty pill: shield, "Certainty", then the large band and its
/// words. Never a percentage. On the result sheet and the disease detail.
class CertaintyPill extends StatelessWidget {
  const CertaintyPill({super.key, required this.certainty, this.tone = PillTone.plain});

  final Certainty certainty;
  final PillTone tone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    return ResultPill(
      tone: tone,
      icon: LineGlyph.shield,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.certaintyLabel, style: AppType.pillCaption(lang)),
          const SizedBox(height: 3),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CertaintyBand(certainty: certainty, size: BandSize.large),
              Text(l10n.certainty(certainty), style: AppType.pillValue(lang)),
            ],
          ),
        ],
      ),
    );
  }
}
