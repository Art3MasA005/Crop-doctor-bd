import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';

/// `.handle`: a 30 high strip with a 44 x 5 bar. Tapping it expands or
/// collapses the result sheet.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key, required this.expanded, required this.onTap});

  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: expanded ? context.l10n.collapseSheet : context.l10n.expandSheet,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: const SizedBox(
        height: 30,
        width: double.infinity,
        child: Center(
          child: SizedBox(
            width: 44,
            height: 5,
            child: DecoratedBox(
              decoration: BoxDecoration(color: AppColors.handle, borderRadius: BorderRadius.all(Radius.circular(3))),
            ),
          ),
        ),
      ),
    ),
  );
}
