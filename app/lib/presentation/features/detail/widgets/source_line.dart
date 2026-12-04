import 'package:flutter/widgets.dart';

import '../../../../domain/entities/disease_guidance.dart';
import '../../../l10n/app_language.dart';
import '../../../theme/app_typography.dart';

/// "Source: BRRI, আধুনিক ধানের চাষ ২০২৫, পৃ. ৮৫" under quoted guidance, or
/// the same reference written in English when the app is in English.
class SourceLine extends StatelessWidget {
  const SourceLine(this.citation, {super.key});

  final Citation citation;

  static String label(Citation c) => [
    c.publisher,
    [c.title, ?c.edition].join(' '),
    c.at,
  ].join(', ');

  @override
  Widget build(BuildContext context) {
    final shown = citation.inLanguage(context.language);
    final script = identical(shown, citation) ? AppLanguage.bn : AppLanguage.en;
    return Text(context.l10n.sourceLine(label(shown)), style: AppType.sourceLine(script));
  }
}
