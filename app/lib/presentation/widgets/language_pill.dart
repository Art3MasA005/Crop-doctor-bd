import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../providers/language_controller.dart';
import '../theme/app_layout.dart';
import '../theme/app_surfaces.dart';
import '../theme/app_typography.dart';
import 'line_icon.dart';
import 'pressable.dart';
import 'surface.dart';

/// Globe + the name of the other language ("বাংলা" or "English"). Tapping
/// switches the whole app, with the 400 ms cross-fade.
class LanguagePill extends ConsumerWidget {
  const LanguagePill({super.key, this.flat = false});

  /// Auth screens: white with a grey border instead of glass.
  final bool flat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final recipe = flat ? AppSurfaces.authFlat : AppSurfaces.glass;
    return Pressable(
      onTap: () => ref.read(languageProvider.notifier).toggle(),
      semanticLabel: '${l10n.changeLanguage}. ${l10n.otherLanguageName}',
      child: Surface(
        recipe: recipe,
        borderRadius: BorderRadius.circular(AppSize.pillMinHeight / 2),
        padding: const EdgeInsets.only(left: 12, right: 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: AppSize.pillMinHeight - 2 * Surface.inset(recipe)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LineIcon(LineGlyph.globe, size: 20, strokeWidth: 2),
              const SizedBox(width: 8),
              Text(l10n.otherLanguageName, style: AppType.pillLabel(context.appLanguage)),
            ],
          ),
        ),
      ),
    );
  }
}
