import 'package:flutter/widgets.dart';

import '../../../../domain/entities/disease_guidance.dart';
import '../../../l10n/app_language.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/segmented_control.dart';
import 'detail_section.dart';
import 'guidance_list.dart';
import 'not_verified_placeholder.dart';

enum TreatmentType { cultural, chemical }

/// "What to do": Without chemicals | Chemical, then the sourced advice or
/// the placeholder. Chemical advice always comes with the cautions its
/// source attaches, and with no advice the chemical tab still says that no
/// source has been added, because a chemical treatment is never shown
/// without one.
class TreatmentSection extends StatelessWidget {
  const TreatmentSection({
    super.key,
    required this.type,
    required this.onChanged,
    this.guidance = DiseaseGuidance.none,
  });

  final TreatmentType type;
  final ValueChanged<TreatmentType> onChanged;
  final DiseaseGuidance guidance;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = switch (type) {
      TreatmentType.cultural => guidance.cultural,
      TreatmentType.chemical => guidance.chemical,
    };
    final showCautions = type == TreatmentType.chemical && items.isNotEmpty && guidance.warnings.isNotEmpty;
    return DetailSection(
      title: l10n.whatToDo,
      children: [
        SegmentedControl<TreatmentType>(
          values: TreatmentType.values,
          selected: type,
          semanticLabel: l10n.treatmentType,
          labelOf: (t) => switch (t) {
            TreatmentType.cultural => l10n.treatmentCultural,
            TreatmentType.chemical => l10n.treatmentChemical,
          },
          onChanged: onChanged,
        ),
        if (items.isEmpty) const NotVerifiedPlaceholder() else GuidanceList(items),
        if (type == TreatmentType.chemical && items.isEmpty)
          Text(l10n.sourceNotAdded, style: AppType.sourceLine(context.appLanguage)),
        if (showCautions) ...[
          Semantics(header: true, child: Text(l10n.chemicalCaution, style: AppType.note(context.appLanguage))),
          GuidanceList(guidance.warnings),
        ],
      ],
    );
  }
}
