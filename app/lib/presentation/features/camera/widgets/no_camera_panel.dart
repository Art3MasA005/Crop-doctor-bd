import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/css.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/surface.dart';

/// `.noperm`: replaces the preview when the camera is off. Content sits at
/// the bottom of a soft green panel: camera-off icon, title, body, then
/// "Use gallery" and "Allow camera".
class NoCameraPanel extends StatelessWidget {
  const NoCameraPanel({super.key, required this.onUseGallery, required this.onAllowCamera});

  final VoidCallback onUseGallery;
  final VoidCallback onAllowCamera;

  /// The panel ends this far above the screen bottom, leaving a strip of
  /// background above the controls sheet.
  static const bottomGap = 226.0;
  static const _gap = 14.0;
  static const _iconCircle = 64.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    final recipe = AppSurfaces.limeGlass;
    final children = <Widget>[
      Align(
        alignment: Alignment.centerLeft,
        child: Surface(
          recipe: recipe,
          borderRadius: BorderRadius.circular(_iconCircle / 2),
          child: SizedBox.square(
            dimension: _iconCircle - 2 * Surface.inset(recipe),
            child: const Center(child: LineIcon(LineGlyph.cameraOff, size: 30, strokeWidth: 2)),
          ),
        ),
      ),
      Semantics(header: true, child: Text(l10n.cameraOffTitle, style: AppType.uncertainTitle(lang))),
      Text(l10n.cameraOffBody, style: AppType.body(lang)),
      AppButton(label: l10n.useGallery, icon: const ButtonIcon(LineGlyph.gallery), onPressed: onUseGallery),
      AppButton(label: l10n.allowCamera, style: AppButtonStyle.outline, onPressed: onAllowCamera),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: Css.linear(
          160,
          const [AppColors.noCameraTop, AppColors.noCameraMid, AppColors.noCameraEnd],
          const [0, 0.6, 1],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(22, topInset(context) + 72, 22, 34),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: _gap), children[i]],
          ],
        ),
      ),
    );
  }
}
