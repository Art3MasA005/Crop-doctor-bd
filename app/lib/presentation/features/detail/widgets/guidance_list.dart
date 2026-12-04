import 'package:flutter/widgets.dart';

import '../../../../domain/entities/disease_guidance.dart';
import '../../../l10n/app_language.dart';
import '../../../theme/app_typography.dart';
import 'source_line.dart';

/// Quoted guidance, one paragraph per item, each traceable to its source.
///
/// When every item comes from the same page the source is printed once at
/// the end; otherwise under each item, so no sentence is ever separated from
/// where it came from. In English the translation is shown when there is
/// one; otherwise the Bangla quote, in the Bangla type.
class GuidanceList extends StatelessWidget {
  const GuidanceList(this.items, {super.key});

  final List<Guidance> items;

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    final language = context.language;
    final shared = items.map((g) => SourceLine.label(g.citation)).toSet().length == 1;
    Text body(Guidance g) =>
        Text(g.textIn(language), style: AppType.body(g.isTranslatedIn(language) ? AppLanguage.en : AppLanguage.bn));
    final children = <Widget>[
      for (final item in items) ...[body(item), if (!shared) SourceLine(item.citation)],
      if (shared) SourceLine(items.first.citation),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: _gap), children[i]],
      ],
    );
  }
}
