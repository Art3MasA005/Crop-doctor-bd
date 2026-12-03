import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/surface.dart';

/// `dl.list`: term on the left, value on the right, rows split by 1 px
/// lines. A null value reads "Not measured yet".
class InfoList extends StatelessWidget {
  const InfoList({super.key, required this.rows});

  final List<(String term, String? value)> rows;

  @override
  Widget build(BuildContext context) => Surface(
    recipe: AppSurfaces.glass,
    borderRadius: BorderRadius.circular(AppRadius.tile),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (term, value)) in rows.indexed) ...[
          if (i > 0) const SizedBox(height: 1, child: ColoredBox(color: AppColors.line)),
          _InfoRow(term: term, value: value ?? context.l10n.reliabilityNotMeasured),
        ],
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.term, required this.value});

  final String term;
  final String value;

  @override
  Widget build(BuildContext context) {
    final lang = context.appLanguage;
    return Semantics(
      container: true,
      label: '$term. $value',
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.listRowMinHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              children: [
                Expanded(child: Text(term, style: AppType.infoTerm(lang))),
                const SizedBox(width: 12),
                Text(value, style: AppType.figure(lang), textAlign: TextAlign.end),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
