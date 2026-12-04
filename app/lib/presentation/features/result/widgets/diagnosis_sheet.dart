import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/entities/certainty.dart';
import '../../../../domain/entities/scan_record.dart';
import '../../../l10n/app_language.dart';
import '../../../l10n/labels.dart';
import '../../../motion/entrance_stagger.dart';
import '../../../providers/disease_guidance_providers.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/line_icon.dart';
import 'caution_note.dart';
import 'certainty_pill.dart';
import 'other_possibilities.dart';
import 'result_pill.dart';
import 'result_sheet_frame.dart';
import 'sheet_handle.dart';
import 'status_chip.dart';

/// The result sheet for a diagnosis (`resultSheet`): status, name, crop,
/// notes, then Certainty, What to do, Consult an officer (Likely only) and
/// Other possibilities. "Show anyway" uses it too, with one segment.
class DiagnosisSheet extends ConsumerWidget {
  const DiagnosisSheet({
    super.key,
    required this.diagnosis,
    required this.alternatives,
    required this.notes,
    required this.expanded,
    required this.othersOpen,
    required this.onToggleExpanded,
    required this.onToggleOthers,
    required this.onDetails,
    required this.onScanAnother,
  });

  final Diagnosis diagnosis;
  final List<String> alternatives;
  final List<String> notes;
  final bool expanded;
  final bool othersOpen;
  final VoidCallback onToggleExpanded;
  final VoidCallback onToggleOthers;
  final VoidCallback onDetails;
  final VoidCallback onScanAnother;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    final certainty = diagnosis.certainty;
    final healthy = diagnosis.isHealthy;
    // "Not verified yet" only while no sourced treatment exists for the class;
    // claiming it when the detail screen has cited advice misleads the farmer.
    final guidance = ref.watch(diseaseGuidanceProvider(diagnosis.classId)).valueOrNull;
    final sourced = guidance != null && (guidance.cultural.isNotEmpty || guidance.chemical.isNotEmpty);
    final whatToDo = sourced ? l10n.seeTreatment : l10n.notVerifiedYet;

    final head = <Widget>[
      StatusChip(healthy: healthy),
      Semantics(header: true, child: Text(l10n.diseaseName(diagnosis.classId), style: AppType.diseaseXl(lang))),
      Text(l10n.crop(diagnosis.crop), style: AppType.cropSubtitle(lang)),
      for (final note in notes) CautionNote(text: note),
    ];

    final pills = <Widget>[
      CertaintyPill(certainty: certainty),
      if (!healthy)
        ResultPill(
          tone: PillTone.lime,
          icon: LineGlyph.leaf,
          onTap: onDetails,
          semanticLabel: '${l10n.whatToDo}. $whatToDo',
          trailing: const LineIcon(LineGlyph.chevronRight),
          child: _PillText(
            caption: l10n.whatToDo,
            captionColor: AppColors.onLime,
            value: Text(whatToDo, style: AppType.pillValue(lang)),
          ),
        ),
      if (certainty == Certainty.likely)
        ResultPill(
          tone: PillTone.warn,
          icon: LineGlyph.person,
          child: _PillText(
            value: Text(l10n.consultOfficer, style: AppType.pillValue(lang)),
            caption: l10n.beforeYouTreat,
            captionBelow: true,
          ),
        ),
      if (alternatives.isNotEmpty)
        OtherPossibilities(alternatives: alternatives, open: othersOpen, onToggle: onToggleOthers),
    ];

    return ResultSheetFrame(
      handle: SheetHandle(expanded: expanded, onTap: onToggleExpanded),
      body: [
        for (var i = 0; i < head.length; i++) StaggerItem(index: i, child: head[i]),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < pills.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              StaggerItem(index: head.length + i, child: pills[i]),
            ],
          ],
        ),
      ],
      footer: [
        if (healthy)
          AppButton(label: l10n.scanAnotherLeaf, icon: const ButtonIcon(LineGlyph.camera), onPressed: onScanAnother)
        else
          AppButton(
            label: l10n.viewDetails,
            icon: const ButtonIcon(LineGlyph.arrowRight, size: 22, strokeWidth: 2.2, after: true),
            onPressed: onDetails,
          ),
      ],
    );
  }
}

/// `.ptxt`: a small caption and a value, 3 apart. "Consult an officer" puts
/// its caption under the value.
class _PillText extends StatelessWidget {
  const _PillText({
    required this.caption,
    required this.value,
    this.captionColor = AppColors.inkSoft,
    this.captionBelow = false,
  });

  final String caption;
  final Widget value;
  final Color captionColor;
  final bool captionBelow;

  @override
  Widget build(BuildContext context) {
    final label = Text(caption, style: AppType.pillCaption(context.appLanguage, color: captionColor));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: captionBelow ? [value, const SizedBox(height: 3), label] : [label, const SizedBox(height: 3), value],
    );
  }
}
