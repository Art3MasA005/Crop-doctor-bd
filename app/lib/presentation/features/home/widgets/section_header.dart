import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/pressable.dart';
import '../../../widgets/surface.dart';

/// `.sechead`: section title on the left, a glass pill link on the right,
/// 8 extra above.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, required this.action, required this.onAction});

  final String title;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final lang = context.appLanguage;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: Semantics(header: true, child: Text(title, style: AppType.sectionTitle(lang))),
          ),
          const SizedBox(width: 12),
          Pressable(
            onTap: onAction,
            semanticLabel: action,
            child: Surface(
              recipe: AppSurfaces.glass,
              borderRadius: BorderRadius.circular(AppSize.pillMinHeight / 2),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: AppSize.pillMinHeight - 2 * Surface.inset(AppSurfaces.glass)),
                child: Center(widthFactor: 1, child: Text(action, style: AppType.pillLabel(lang))),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
