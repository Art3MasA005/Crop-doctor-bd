import 'package:flutter/widgets.dart';

import '../../../../domain/entities/crop.dart';
import '../../../l10n/app_language.dart';
import '../../../l10n/labels.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/crop_icon.dart';
import '../../../widgets/pressable.dart';
import '../../../widgets/surface.dart';

/// Where a chip sits: Home's row, or the camera's controls sheet.
enum CropChipPlacement {
  /// 60 high, 44 thumb, glass; selected uses the dark gradient.
  home(AppSize.chipHeight, AppSize.chipThumb),

  /// `.sheet.ctl .chip`: 54 high, 40 thumb, flat white .45 with a white .8
  /// border over the sheet's blur; selected is flat ink.
  sheet(54, 40);

  const CropChipPlacement(this.height, this.thumb);
  final double height;
  final double thumb;
}

/// Pill with the crop icon and name. Selected is dark with white text. A
/// null [crop] is Auto.
class CropChip extends StatelessWidget {
  const CropChip({
    super.key,
    required this.crop,
    required this.selected,
    required this.onTap,
    this.placement = CropChipPlacement.home,
    this.withIcon = true,
    this.label,
  });

  final Crop? crop;
  final bool selected;
  final VoidCallback onTap;
  final CropChipPlacement placement;

  /// History's filter chips are text only (`padding: 0 18px`).
  final bool withIcon;

  /// Replaces the crop's name, for History's "All" in place of Auto.
  final String? label;

  static final _sheetIdle = SurfaceRecipe(
    base: AppColors.sheetChipFill,
    border: AppColors.sheetChipBorder,
    highlight: AppColors.glassHighlight,
    shadows: AppSurfaces.glass.shadows,
    blur: true,
  );

  static final _sheetSelected = SurfaceRecipe(
    base: AppColors.ink,
    border: AppColors.ink,
    highlight: AppColors.darkHighlight,
    shadows: AppSurfaces.dark.shadows,
  );

  SurfaceRecipe get _recipe => switch ((placement, selected)) {
    (CropChipPlacement.home, true) => AppSurfaces.dark.withBorder(AppColors.ink),
    (CropChipPlacement.home, false) => AppSurfaces.glass,
    (CropChipPlacement.sheet, true) => _sheetSelected,
    (CropChipPlacement.sheet, false) => _sheetIdle,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final crop = this.crop;
    final label = this.label ?? (crop == null ? l10n.cropAuto : l10n.crop(crop));
    final style = AppType.chip(context.appLanguage);
    final recipe = _recipe;
    return Pressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: label,
      child: Surface(
        recipe: recipe,
        borderRadius: BorderRadius.circular(placement.height / 2),
        padding: EdgeInsets.only(left: withIcon ? 7 : 18, right: 18),
        child: SizedBox(
          height: placement.height - 2 * Surface.inset(recipe),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (withIcon) ...[ClipOval(child: CropIcon(crop, size: placement.thumb)), const SizedBox(width: 10)],
              Text(label, style: selected ? style.copyWith(color: AppColors.white) : style),
            ],
          ),
        ),
      ),
    );
  }
}
