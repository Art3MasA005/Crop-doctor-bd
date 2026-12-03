import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/model_report.dart';
import '../../l10n/app_language.dart';
import '../../providers/model_report_providers.dart';
import '../../theme/app_typography.dart';
import '../../widgets/sub_page_scaffold.dart';
import 'report_format.dart';
import 'widgets/crop_accuracy_list.dart';
import 'widgets/limitations_list.dart';
import 'widgets/rejection_card.dart';
import 'widgets/reliability_stat.dart';

/// "How reliable is this?" (depth 2): how often the app is right on photos
/// it never learned from, field first, and what it cannot do.
///
/// Showing this is the point of the project. Every number comes from the
/// bundled `model_report.json` and carries its split; nothing is hardcoded,
/// and anything unmeasured says so.
class ReliabilityScreen extends ConsumerWidget {
  const ReliabilityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    // While loading (one small asset) the screen reads as unmeasured rather
    // than flashing a spinner; an error is already ModelReport.empty.
    final report = ref.watch(modelReportProvider).valueOrNull ?? ModelReport.empty;
    return SubPageScaffold(
      title: l10n.reliabilityTitle,
      children: [
        Text(l10n.reliabilityIntro, style: AppType.body(lang)),
        _AccuracyPair(
          field: _accuracy(context, l10n.reliabilityFieldAccuracy, report.fieldAccuracy, EvalSplit.testField),
          lab: _accuracy(context, l10n.reliabilityLabAccuracy, report.labAccuracy, EvalSplit.testLab),
        ),
        ReliabilityStat(
          title: l10n.reliabilityGap,
          explanation: l10n.reliabilityGapBody,
          value: _gap(context, report),
          tag: '${EvalSplit.testLab.key} vs ${EvalSplit.testField.key}',
        ),
        Semantics(header: true, child: Text(l10n.reliabilityByCrop, style: AppType.sectionTitle(lang))),
        CropAccuracyList(byCrop: report.fieldAccuracyByCrop),
        RejectionCard(notALeaf: report.notALeafRecall, unsupportedCrop: report.unsupportedCropRecall),
        Semantics(header: true, child: Text(l10n.reliabilityLimitsTitle, style: AppType.sectionTitle(lang))),
        const LimitationsList(),
      ],
    );
  }

  static Widget _accuracy(BuildContext context, String title, Measurement? m, EvalSplit split) => ReliabilityStat(
    title: title,
    value: m == null ? null : context.percent(m.rate),
    sampleNote: m == null ? null : context.sampleCount(m),
    tag: split.key,
    highlighted: split == EvalSplit.testField,
  );

  /// The gap only means something next to both of the numbers it joins.
  static String? _gap(BuildContext context, ModelReport report) {
    final gap = report.labFieldGap;
    if (gap == null || report.fieldAccuracy == null || report.labAccuracy == null) return null;
    return context.gapPoints(gap);
  }
}

/// `.g2`: field and lab side by side, equal height. With the phone's text
/// enlarged past [_stackAbove] they stack, field first, so neither card has
/// to squeeze its split tag into half a screen.
class _AccuracyPair extends StatelessWidget {
  const _AccuracyPair({required this.field, required this.lab});

  final Widget field;
  final Widget lab;

  static const _gap = 12.0;
  static const _stackAbove = 1.3;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(1) > _stackAbove) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field,
          const SizedBox(height: _gap),
          lab,
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: field),
          const SizedBox(width: _gap),
          Expanded(child: lab),
        ],
      ),
    );
  }
}
