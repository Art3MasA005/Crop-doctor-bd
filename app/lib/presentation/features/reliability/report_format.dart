import 'package:flutter/widgets.dart';

import '../../../domain/entities/model_report.dart';
import '../../l10n/app_language.dart';

/// Words for the numbers on the Reliability screen. Whole percentages: the
/// test sets are a few hundred photos, so a decimal would claim precision
/// the measurement does not have.
extension ReportFormat on BuildContext {
  String percent(double rate) => l10n.reliabilityPercent(localizedDigits(this, (rate * 100).round().toString()));

  String gapPoints(double gap) => l10n.reliabilityGapValue(localizedDigits(this, (gap * 100).round().toString()));

  /// "452 photos": how much evidence is behind a number. Potato's field
  /// figure rests on a few dozen photos, and the farmer should see that.
  String sampleCount(Measurement m) => l10n.reliabilityPhotoCount(localizedDigits(this, m.sampleCount.toString()));
}
