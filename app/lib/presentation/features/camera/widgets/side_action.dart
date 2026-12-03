import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/pressable.dart';
import '../../../widgets/surface.dart';

/// `.side`: a 58 glass circle with an icon and a small label under it,
/// either side of the shutter (Gallery, History).
class SideAction extends StatelessWidget {
  const SideAction({
    super.key,
    required this.glyph,
    required this.label,
    required this.semanticLabel,
    required this.onPressed,
  });

  final LineGlyph glyph;
  final String label;
  final String semanticLabel;
  final VoidCallback onPressed;

  static const width = 86.0;
  static const _circle = 58.0;

  @override
  Widget build(BuildContext context) {
    final recipe = AppSurfaces.glass;
    return Pressable(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      child: SizedBox(
        width: width,
        child: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Surface(
                recipe: recipe,
                borderRadius: BorderRadius.circular(_circle / 2),
                child: SizedBox.square(
                  dimension: _circle - 2 * Surface.inset(recipe),
                  child: Center(child: LineIcon(glyph, strokeWidth: 2, color: AppColors.ink)),
                ),
              ),
              const SizedBox(height: 3),
              ExcludeSemantics(
                child: Text(label, textAlign: TextAlign.center, style: AppType.sideLabel(context.appLanguage)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
