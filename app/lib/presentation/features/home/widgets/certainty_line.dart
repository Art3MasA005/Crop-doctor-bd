import 'package:flutter/widgets.dart';

import '../../../../domain/entities/certainty.dart';
import '../../../l10n/app_language.dart';
import '../../../l10n/labels.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/certainty_band.dart';

/// `.certline`: a small band and its words, 8 apart.
class CertaintyLine extends StatelessWidget {
  const CertaintyLine({super.key, required this.certainty});

  final Certainty certainty;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      CertaintyBand(certainty: certainty, size: BandSize.small),
      ExcludeSemantics(child: Text(context.l10n.certainty(certainty), style: AppType.certLine(context.appLanguage))),
    ],
  );
}
