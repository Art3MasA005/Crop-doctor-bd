import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/model_report.dart';
import '../../l10n/app_language.dart';
import '../../providers/model_report_providers.dart';
import '../../theme/app_typography.dart';
import '../../widgets/sub_page_scaffold.dart';
import 'widgets/info_list.dart';

/// Settings -> Model info (depth 3), for extension officers and developers.
///
/// The only screen in the app allowed to show a raw confidence percentage
/// (project rule). Everywhere else the farmer sees a Certainty band.
class ModelInfoScreen extends ConsumerWidget {
  const ModelInfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    final report = ref.watch(modelReportProvider).valueOrNull ?? ModelReport.empty;
    final last = ref.watch(lastPredictionProvider);
    String digits(String value) => localizedDigits(context, value);

    final variant = report.variant;
    final size = report.inputSize;
    return SubPageScaffold(
      title: l10n.modelInfo,
      children: [
        Text(l10n.modelInfoIntro, style: AppType.bodySoft(lang)),
        InfoList(
          rows: [
            (l10n.modelInfoVariant, variant == null ? null : l10n.modelInfoVariantValue(variant.toUpperCase())),
            (l10n.modelInfoInputSize, size == null ? null : l10n.modelInfoInputSizeValue(digits('$size'))),
            (
              l10n.modelInfoLastInference,
              last == null ? l10n.modelInfoNoScanYet : l10n.modelInfoLatencyValue(digits('${last.latencyMs}')),
            ),
            (
              l10n.modelInfoTopConfidence,
              last == null
                  ? l10n.modelInfoNoScanYet
                  : l10n.modelInfoConfidenceValue(digits((last.confidence * 100).toStringAsFixed(1))),
            ),
          ],
        ),
        Text(l10n.modelInfoSessionNote, style: AppType.label(lang)),
        Text(l10n.modelInfoPercentNote, style: AppType.label(lang)),
      ],
    );
  }
}
