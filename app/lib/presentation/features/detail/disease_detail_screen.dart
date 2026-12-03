import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../../domain/entities/certainty.dart';
import '../../../domain/entities/scan_record.dart';
import '../../l10n/app_language.dart';
import '../../l10n/labels.dart';
import '../../motion/entrance_stagger.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_layout.dart';
import '../../theme/app_surfaces.dart';
import '../../theme/app_typography.dart';
import '../../widgets/ambient_background.dart';
import '../../widgets/surface.dart';
import '../result/widgets/certainty_pill.dart';
import '../result/widgets/result_pill.dart';
import '../result/widgets/status_chip.dart';
import 'widgets/detail_hero.dart';
import 'widgets/detail_section.dart';
import 'widgets/not_verified_placeholder.dart';
import 'widgets/treatment_section.dart';

/// Disease detail: the scan at the top, then status, name, crop, Certainty
/// and the five content sections.
///
/// Every section shows "Not verified yet". Symptoms, cause, treatment,
/// prevention and when to consult get filled only from sourced BRRI / DAE
/// content, never from guesses.
class DiseaseDetailScreen extends StatefulWidget {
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

  @override
  State<DiseaseDetailScreen> createState() => _DiseaseDetailScreenState();
}

class _DiseaseDetailScreenState extends State<DiseaseDetailScreen> {
  var _treatment = TreatmentType.organic;

  List<Widget> _content(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    final diagnosis = widget.diagnosis;
    return [
      StatusChip(healthy: diagnosis.isHealthy),
      Semantics(header: true, child: Text(l10n.diseaseName(diagnosis.classId), style: AppType.diseaseXl(lang))),
      Text(l10n.crop(diagnosis.crop), style: AppType.cropSubtitle(lang)),
      CertaintyPill(certainty: widget.certainty, tone: PillTone.card),
      DetailSection(title: l10n.detailSymptoms, children: const [NotVerifiedPlaceholder()]),
      DetailSection(title: l10n.detailCause, children: const [NotVerifiedPlaceholder()]),
      TreatmentSection(type: _treatment, onChanged: (type) => setState(() => _treatment = type)),
      DetailSection(title: l10n.detailPrevention, children: const [NotVerifiedPlaceholder()]),
      DetailSection(title: l10n.detailWhenToConsult, children: const [NotVerifiedPlaceholder()]),
    ];
  }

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
                  padding: const EdgeInsets.only(top: DetailHero.height - DiseaseDetailScreen._overlap),
                  child: _body(context),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
