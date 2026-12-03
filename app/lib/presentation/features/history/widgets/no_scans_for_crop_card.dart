import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/surface.dart';

/// The filter matched nothing: the `.empty` card with its title alone.
class NoScansForCropCard extends StatelessWidget {
  const NoScansForCropCard({super.key});

  /// `.empty { margin-top: 6px }`, on top of the list gap.
  static const _topMargin = 6.0;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: _topMargin),
    child: Surface(
      recipe: AppSurfaces.glass,
      borderRadius: BorderRadius.circular(AppRadius.hero),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
      child: Text(context.l10n.noScansForCrop, style: AppType.sheetTitle(context.appLanguage)),
    ),
  );
}
