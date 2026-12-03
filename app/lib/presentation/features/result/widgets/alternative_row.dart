import 'package:flutter/widgets.dart';

import '../../../../domain/entities/certainty.dart';
import '../../../l10n/app_language.dart';
import '../../../l10n/labels.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/certainty_band.dart';
import '../../../widgets/surface.dart';

/// `.alt`: another class the model considered. It always shows as "Not
/// sure" with a one-segment band: the app does not rank alternatives with
/// numbers or claim more for them.
class AlternativeRow extends StatelessWidget {
  const AlternativeRow({super.key, required this.classId});

  final String classId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    return Surface(
      recipe: AppSurfaces.glass,
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        children: [
          Expanded(child: Text(l10n.diseaseName(classId), style: AppType.altName(lang))),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const CertaintyBand(certainty: Certainty.notSure, size: BandSize.small),
              const SizedBox(height: 4),
              Text(l10n.certaintyNotSure, style: AppType.certLine(lang)),
            ],
          ),
        ],
      ),
    );
  }
}
