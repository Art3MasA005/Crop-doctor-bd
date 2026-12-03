import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/pressable.dart';
import '../../../widgets/surface.dart';

/// `.pact`: "Add photo" or "Change photo", plus "Remove photo" in red when
/// there is one. Glass pills 46 high, centred, wrapping with a 10 gap.
class PhotoActions extends StatelessWidget {
  const PhotoActions({super.key, required this.hasPhoto, required this.onPick, required this.onRemove});

  final bool hasPhoto;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: [
        _Pill(label: hasPhoto ? l10n.changePhoto : l10n.addPhoto, onTap: onPick),
        if (hasPhoto) _Pill(label: l10n.removePhoto, onTap: onRemove, color: AppColors.disease),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.onTap, this.color = AppColors.ink});

  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    semanticLabel: label,
    child: Surface(
      recipe: AppSurfaces.glass,
      borderRadius: BorderRadius.circular(AppSize.photoActionHeight / 2),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSize.photoActionHeight - 2 * Surface.inset(AppSurfaces.glass)),
        child: Center(
          widthFactor: 1,
          child: Text(label, style: AppType.pillLabel(context.appLanguage).copyWith(color: color)),
        ),
      ),
    ),
  );
}
