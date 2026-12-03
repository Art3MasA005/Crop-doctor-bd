import 'package:flutter/widgets.dart';

import '../../../../domain/entities/division.dart';
import '../../../l10n/app_language.dart';
import '../../../l10n/labels.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/bottom_sheet_route.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/pressable.dart';

/// Lets the farmer pick one of the eight divisions. Resolves to null when
/// dismissed.
Future<Division?> showDivisionPicker(BuildContext context, {Division? selected}) => Navigator.of(context).push(
  BottomSheetRoute<Division>(
    dismissLabel: context.l10n.back,
    builder: (context) => _DivisionList(selected: selected),
  ),
);

class _DivisionList extends StatelessWidget {
  const _DivisionList({required this.selected});

  final Division? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.fieldDivision, style: AppType.sheetTitle(lang)),
        const SizedBox(height: 8),
        for (final division in Division.values)
          Pressable(
            onTap: () => Navigator.of(context).pop(division),
            selected: division == selected,
            semanticLabel: l10n.division(division),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.roundButton),
              child: Row(
                children: [
                  Expanded(child: Text(l10n.division(division), style: AppType.value(lang))),
                  if (division == selected) const LineIcon(LineGlyph.check, size: 22, color: AppColors.ink),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
