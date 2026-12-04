import 'package:flutter/widgets.dart';

import '../../../../domain/entities/disease_guidance.dart';
import '../../../l10n/app_language.dart';
import '../../../theme/app_typography.dart';

/// "Source: BRRI, আধুনিক ধানের চাষ ২০২৫, পৃ. ৮৫" under quoted guidance.
class SourceLine extends StatelessWidget {
  const SourceLine(this.citation, {super.key});

  final Citation citation;

  static String label(Citation c) => [
    c.publisher,
    [c.title, ?c.edition].join(' '),
    c.at,
  ].join(', ');

  @override
  Widget build(BuildContext context) =>
      Text(context.l10n.sourceLine(label(citation)), style: AppType.sourceLine(AppLanguage.bn));
}
