import 'package:flutter/widgets.dart';

import '../../../../domain/entities/model_report.dart';
import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/surface.dart';
import '../report_format.dart';
import 'measured_value.dart';
import 'split_tag.dart';

/// "Saying no correctly": one row per rejection class, never one merged
/// number: the two classes ask the user to do different things.
///
/// The handoff draws a single figure tagged `test_field`, but the field test
/// set has no unsupported-crop photos: that rate is measured on lab photos
/// only (model card, Limitations). Each row therefore carries its own split,
/// and a lab-only row says plainly that the field rate is likely lower.
class RejectionCard extends StatelessWidget {
  const RejectionCard({super.key, required this.notALeaf, required this.unsupportedCrop});

  final Measurement? notALeaf;
  final Measurement? unsupportedCrop;

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    final children = <Widget>[
      Semantics(header: true, child: Text(l10n.reliabilitySayingNo, style: AppType.value(lang))),
      Text(l10n.reliabilitySayingNoBody, style: AppType.label(lang)),
      _RejectionRow(title: l10n.reliabilityRejectNotALeaf, measurement: notALeaf),
      const SizedBox(height: 1, child: ColoredBox(color: AppColors.line)),
      _RejectionRow(title: l10n.reliabilityRejectUnsupported, measurement: unsupportedCrop),
    ];
    return Surface(
      recipe: AppSurfaces.glass,
      borderRadius: BorderRadius.circular(AppRadius.tile),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: _gap), children[i]],
        ],
      ),
    );
  }
}

class _RejectionRow extends StatelessWidget {
  const _RejectionRow({required this.title, required this.measurement});

  final String title;
  final Measurement? measurement;

  @override
  Widget build(BuildContext context) {
    final lang = context.appLanguage;
    final m = measurement;
    final value = m == null ? null : context.percent(m.rate);
    final count = m == null ? null : context.sampleCount(m);
    // Unmeasured: tag the split the number belongs on, which is the field.
    final tag = (m?.split ?? EvalSplit.testField).key;
    final labOnly = m != null && m.split == EvalSplit.testLab ? context.l10n.reliabilityLabOnlyNote : null;
    return Semantics(
      container: true,
      label: [title, value ?? context.l10n.reliabilityNotMeasured, ?count, tag, ?labOnly].join('. '),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Text(title, style: AppType.body(lang)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 10,
              children: [
                MeasuredValue(value),
                if (count != null) Flexible(child: Text(count, style: AppType.label(lang))),
              ],
            ),
            SplitTag(tag),
            if (labOnly != null) Text(labOnly, style: AppType.label(lang)),
          ],
        ),
      ),
    );
  }
}
