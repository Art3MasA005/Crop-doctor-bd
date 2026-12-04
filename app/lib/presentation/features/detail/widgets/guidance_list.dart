import 'package:flutter/widgets.dart';

import '../../../../domain/entities/disease_guidance.dart';
import '../../../theme/app_typography.dart';
import 'source_line.dart';

/// Quoted guidance, one paragraph per item, each traceable to its source.
///
/// When every item comes from the same page the source is printed once at
/// the end; otherwise under each item, so no sentence is ever separated from
/// where it came from. The text is always Bangla (it is quoted, not
/// translated), so it uses the Bangla type in either app language.
class GuidanceList extends StatelessWidget {
  const GuidanceList(this.items, {super.key});

  final List<Guidance> items;

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    final shared = items.map((g) => SourceLine.label(g.citation)).toSet().length == 1;
    final style = AppType.body(AppLanguage.bn);
    final children = <Widget>[
      for (final item in items) ...[Text(item.text, style: style), if (!shared) SourceLine(item.citation)],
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
