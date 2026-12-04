import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/certainty.dart';
import '../../../domain/entities/disease_guidance.dart';
import '../../../domain/entities/scan_record.dart';
import '../../l10n/app_language.dart';
import '../../l10n/labels.dart';
import '../../providers/disease_guidance_providers.dart';
import '../../motion/entrance_stagger.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_layout.dart';
import '../../theme/app_surfaces.dart';
import '../../theme/app_typography.dart';
import '../../widgets/ambient_background.dart';
import '../../widgets/status_bar_scrim.dart';
import '../../widgets/surface.dart';
import '../result/widgets/certainty_pill.dart';
import '../result/widgets/result_pill.dart';
import '../result/widgets/status_chip.dart';
import 'widgets/detail_hero.dart';
import 'widgets/detail_section.dart';
import 'widgets/guidance_list.dart';
import 'widgets/not_verified_placeholder.dart';
import 'widgets/treatment_section.dart';

/// Disease detail: the scan at the top, then status, name, crop, Certainty
/// and the five content sections.
///
/// Each section shows guidance quoted from BRRI, BARI, BWMRI or DAE
/// publications with its source, or "Not verified yet" where none has been
/// found: never a guess.
class DiseaseDetailScreen extends ConsumerStatefulWidget {
  const DiseaseDetailScreen({
    super.key,
    required this.diagnosis,
    required this.certainty,
    required this.image,
    this.photoBytes,
  });

  /// The class shown: the diagnosis, or after "Show anyway" the best guess.
  final Diagnosis diagnosis;

  /// The record's certainty, so a revealed guess keeps its one segment.
  final Certainty certainty;
  final ScanImage image;
  final Uint8List? photoBytes;

  /// Body overlaps the hero by 34 with a 32 radius top.
  static const _overlap = 34.0;
  static const _gap = 14.0;
  static const _bodyTop = DetailHero.height - _overlap;

  @override
  ConsumerState<DiseaseDetailScreen> createState() => _DiseaseDetailScreenState();
}

class _DiseaseDetailScreenState extends ConsumerState<DiseaseDetailScreen> {
  var _treatment = TreatmentType.cultural;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  List<Widget> _content(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    final diagnosis = widget.diagnosis;
    // Loading or failed content reads as "nothing sourced": the placeholders
    // are already the honest answer, so there is no spinner.
    final guidance = ref.watch(diseaseGuidanceProvider(diagnosis.classId)).valueOrNull ?? DiseaseGuidance.none;
    // Any quoted section on an English screen is a translation, so any one of
    // them needs the note saying so.
    final hasGuidance = [
      guidance.symptoms,
      guidance.cause,
      guidance.whenToConsult,
      ...guidance.cultural,
      ...guidance.chemical,
      ...guidance.prevention,
    ].any((g) => g != null);
    return [
      StatusChip(healthy: diagnosis.isHealthy),
      Semantics(header: true, child: Text(l10n.diseaseName(diagnosis.classId), style: AppType.diseaseXl(lang))),
      Text(l10n.crop(diagnosis.crop), style: AppType.cropSubtitle(lang)),
      CertaintyPill(certainty: widget.certainty, tone: PillTone.card),
      if (hasGuidance && lang == AppLanguage.en) Text(l10n.guidanceTranslated, style: AppType.bodySoft(lang)),
      _section(l10n.detailSymptoms, [?guidance.symptoms]),
      _section(l10n.detailCause, [?guidance.cause]),
      TreatmentSection(type: _treatment, guidance: guidance, onChanged: (type) => setState(() => _treatment = type)),
      _section(l10n.detailPrevention, guidance.prevention),
      _section(l10n.detailWhenToConsult, [?guidance.whenToConsult]),
    ];
  }

  static Widget _section(String title, List<Guidance> items) => DetailSection(
    title: title,
    children: [if (items.isEmpty) const NotVerifiedPlaceholder() else GuidanceList(items)],
  );

  Widget _body(BuildContext context) {
    const radius = BorderRadius.vertical(top: Radius.circular(AppRadius.sheet));
    final content = _content(context);
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: AppSurfaces.backdrop(),
        child: DecoratedBox(
          decoration: const BoxDecoration(color: AppColors.detailBody),
          child: CustomPaint(
            foregroundPainter: const InsetHighlightPainter(color: AppColors.sheetBorder, borderRadius: radius),
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 40 + MediaQuery.paddingOf(context).bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < content.length; i++) ...[
                    if (i > 0) const SizedBox(height: DiseaseDetailScreen._gap),
                    StaggerItem(index: i, child: content[i]),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.background,
    child: Stack(
      children: [
        const Positioned.fill(child: AmbientBackground()),
        EntranceStagger(
          child: SingleChildScrollView(
            controller: _scroll,
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: DetailHero(
                    image: widget.image,
                    bytes: widget.photoBytes,
                    onBack: () => Navigator.of(context).pop(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: DiseaseDetailScreen._bodyTop),
                  child: _body(context),
                ),
              ],
            ),
          ),
        ),
        StatusBarScrim(controller: _scroll, contentTop: DiseaseDetailScreen._bodyTop),
      ],
    ),
  );
}
