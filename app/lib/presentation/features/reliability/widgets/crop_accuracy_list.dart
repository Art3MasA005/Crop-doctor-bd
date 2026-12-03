import 'package:flutter/widgets.dart';

import '../../../../domain/entities/crop.dart';
import '../../../../domain/entities/model_report.dart';
import '../../../l10n/app_language.dart';
import '../../../l10n/labels.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/crop_icon.dart';
import '../../../widgets/surface.dart';
import '../report_format.dart';
import 'measured_value.dart';
import 'split_tag.dart';

/// "By crop": field accuracy for each supported crop, in the design's crop
/// order. A crop with no field photos says "Not measured yet".
class CropAccuracyList extends StatelessWidget {
  const CropAccuracyList({super.key, required this.byCrop});

  final Map<Crop, Measurement> byCrop;

  @override
  Widget build(BuildContext context) => Surface(
    recipe: AppSurfaces.glass,
    borderRadius: BorderRadius.circular(AppRadius.tile),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, crop) in Crop.values.indexed) ...[
          if (i > 0) const SizedBox(height: 1, child: ColoredBox(color: AppColors.line)),
          _CropRow(crop: crop, measurement: byCrop[crop]),
        ],
      ],
    ),
  );
}

class _CropRow extends StatelessWidget {
  const _CropRow({required this.crop, required this.measurement});

  final Crop crop;
  final Measurement? measurement;

  static const _iconSize = 46.0;

  @override
  Widget build(BuildContext context) {
    final lang = context.appLanguage;
    final name = context.l10n.crop(crop);
    final m = measurement;
    final value = m == null ? null : context.percent(m.rate);
    final count = m == null ? null : context.sampleCount(m);
    final tag = EvalSplit.testField.key;
    return Semantics(
      container: true,
      label: [name, value ?? context.l10n.reliabilityNotMeasured, ?count, tag].join('. '),
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.listRowMinHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            // A Wrap, not a Row: at large text sizes the number drops under
            // the crop name instead of overflowing off the card.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CropIcon(crop, size: _iconSize),
                    const SizedBox(width: 14),
                    Flexible(child: Text(name, style: AppType.value(lang))),
                  ],
                ),
                // `.tag{align-self:flex-start}`: value and tag share a left edge.
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    MeasuredValue(value),
                    if (count != null) Text(count, style: AppType.label(lang)),
                    SplitTag(tag),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
