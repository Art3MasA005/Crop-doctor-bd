import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_typography.dart';

/// A measured number, or "Not measured yet" when [text] is null. There is
/// no third state: a missing value is never shown as zero or a dash.
class MeasuredValue extends StatelessWidget {
  const MeasuredValue(this.text, {super.key, this.large = false, this.textAlign});

  final String? text;

  /// The headline cards set their number in the KPI face.
  final bool large;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final lang = context.appLanguage;
    final value = text;
    if (value == null) {
      return Text(context.l10n.reliabilityNotMeasured, style: AppType.notMeasured(lang), textAlign: textAlign);
    }
    return Text(value, style: large ? AppType.kpi : AppType.figure(lang), textAlign: textAlign);
  }
}
